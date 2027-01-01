# frozen_string_literal: true

require 'minitest/autorun'
require 'tmpdir'
require 'pathname'
require 'open3'
require 'rbconfig'
require 'tempfile'
require 'yaml'
require 'json'
require 'thread'

# Small reference policies used to verify the security contracts documented by
# the Ruby engineering rules. These are test fixtures, not a production library.
module Pass7E3
  class RejectedInput < StandardError; end
  class ForbiddenOperation < StandardError; end
  class OutputLimitExceeded < RejectedInput; end

  class CommandTimeout < RejectedInput
    attr_reader :pid

    def initialize(pid)
      @pid = pid
      super("command timed out and process group was terminated (pid #{pid})")
    end
  end

  class Dispatcher
    def initialize(handlers)
      @handlers = handlers.freeze
    end

    def call(name, *args)
      handler = @handlers[name.to_s]
      raise ForbiddenOperation, 'operation is not allow-listed' unless handler

      handler.call(*args)
    end
  end

  class ExistingPathBoundary
    def initialize(root)
      @root = File.realpath(root)
    end

    # Resolves an existing target and rejects both lexical traversal and
    # symlink escapes. It deliberately does not claim race-free write safety.
    def resolve(relative_path)
      path = Pathname.new(relative_path.to_s)
      raise RejectedInput, 'absolute paths are not accepted' if path.absolute?

      candidate = File.expand_path(path.to_s, @root)
      raise RejectedInput, 'path escapes configured root' unless inside?(@root, candidate)

      resolved = File.realpath(candidate)
      raise RejectedInput, 'resolved path escapes configured root' unless inside?(@root, resolved)

      resolved
    rescue Errno::ENOENT, Errno::EACCES => e
      raise RejectedInput, "path cannot be resolved: #{e.class}"
    end

    private

    def inside?(root, candidate)
      candidate == root || candidate.start_with?(root + File::SEPARATOR)
    end
  end

  class JsonBoundary
    def initialize(max_bytes: 16_384, max_nesting: 32)
      @max_bytes = max_bytes
      @max_nesting = max_nesting
    end

    def parse(input)
      value = input.to_s
      raise RejectedInput, 'payload too large' if value.bytesize > @max_bytes

      options = { max_nesting: @max_nesting }
      # json >= 3.0 removed create_additions and disables additions by default.
      options[:create_additions] = false if JSON::VERSION.split('.').first.to_i < 3
      JSON.parse(value, **options)
    rescue JSON::ParserError, JSON::NestingError => e
      raise RejectedInput, "invalid JSON: #{e.class}"
    end
  end

  class IntegerBoundary
    def parse(input)
      Integer(input, 10)
    rescue ArgumentError, TypeError
      raise RejectedInput, 'expected a whole base-10 integer'
    end
  end

  class TextBoundary
    MAX_BYTES = 1_024
    MAX_PATTERN_BYTES = 256

    def match?(pattern, input)
      value = input.to_s
      raise RejectedInput, 'input exceeds byte limit' if value.bytesize > MAX_BYTES
      raise RejectedInput, 'invalid text encoding' unless value.valid_encoding?
      raise RejectedInput, 'pattern exceeds byte limit' if pattern.source.bytesize > MAX_PATTERN_BYTES

      pattern.match?(value)
    end
  end

  # Race-resistant creation fixture: refuses overwrite and symlink targets,
  # validates the resolved parent directory, and uses O_NOFOLLOW where available.
  class AtomicFileBoundary
    def initialize(root)
      @root = File.realpath(root)
    end

    def create(relative_path, content = '')
      path = Pathname.new(relative_path.to_s)
      raise RejectedInput, 'absolute paths are not accepted' if path.absolute?

      candidate = File.expand_path(path.to_s, @root)
      raise RejectedInput, 'path escapes configured root' unless inside?(@root, candidate)

      parent = File.dirname(candidate)
      raise RejectedInput, 'parent escapes configured root' unless inside?(@root, parent)
      raise RejectedInput, 'parent is not an existing directory' unless File.directory?(parent)

      resolved_parent = File.realpath(parent)
      raise RejectedInput, 'resolved parent escapes configured root' unless inside?(@root, resolved_parent)

      flags = File::WRONLY | File::CREAT | File::EXCL
      flags |= File::NOFOLLOW if defined?(File::NOFOLLOW)
      File.open(candidate, flags, 0o600) { |file| file.write(content) }
      candidate
    rescue Errno::EEXIST
      raise RejectedInput, 'refusing to overwrite an existing path or symlink'
    rescue Errno::ELOOP
      raise RejectedInput, 'refusing to follow a symlink target'
    rescue Errno::ENOENT, Errno::EACCES => e
      raise RejectedInput, "path cannot be created safely: #{e.class}"
    end

    private

    def inside?(root, candidate)
      candidate == root || candidate.start_with?(root + File::SEPARATOR)
    end
  end

  class BoundedCommand
    Result = Struct.new(:stdout, :stderr, :status, keyword_init: true)

    def initialize(executable:, argv:, timeout_seconds: 5, max_output_bytes: 16_384, env: {})
      @executable = executable
      @argv = argv.map(&:to_s)
      @timeout_seconds = timeout_seconds
      @max_output_bytes = max_output_bytes
      @env = env
    end

    def run
      stdout_read, stdout_write = IO.pipe
      stderr_read, stderr_write = IO.pipe
      pid = Process.spawn(
        @env, @executable, *@argv,
        out: stdout_write, err: stderr_write,
        pgroup: true, unsetenv_others: true
      )
      stdout_write.close
      stderr_write.close
      stdout = +''
      stderr = +''
      readers = [stdout_read, stderr_read]
      deadline = monotonic_now + @timeout_seconds
      until readers.empty?
        remaining = deadline - monotonic_now
        if remaining <= 0
          terminate_process_group(pid)
          raise CommandTimeout.new(pid)
        end
        ready, = IO.select(readers, nil, nil, [remaining, 0.05].min)
        next unless ready

        ready.each do |io|
          begin
            chunk = io.read_nonblock(4_096)
            if io.equal?(stdout_read)
              stdout << chunk
            else
              stderr << chunk
            end
            if stdout.bytesize + stderr.bytesize > @max_output_bytes
              terminate_process_group(pid)
              raise OutputLimitExceeded, 'command output exceeded configured byte limit'
            end
          rescue IO::WaitReadable
            next
          rescue EOFError
            readers.delete(io)
          end
        end
      end
      _pid, status = Process.wait2(pid)
      Result.new(stdout: stdout, stderr: stderr, status: status)
    ensure
      [stdout_read, stdout_write, stderr_read, stderr_write].each do |io|
        io.close if io && !io.closed?
      end
    end

    private

    def monotonic_now
      Process.clock_gettime(Process::CLOCK_MONOTONIC)
    end

    def terminate_process_group(pid)
      begin
        Process.kill('TERM', -pid)
      rescue Errno::ESRCH
        nil
      end
      deadline = monotonic_now + 1.0
      loop do
        begin
          return if Process.waitpid(pid, Process::WNOHANG)
        rescue Errno::ECHILD
          return
        end
        if monotonic_now >= deadline
          begin
            Process.kill('KILL', -pid)
          rescue Errno::ESRCH
            nil
          end
          begin
            Process.waitpid(pid)
          rescue Errno::ECHILD
            nil
          end
          return
        end
        sleep 0.01
      end
    end
  end

  class WorkerSupervisor
    attr_reader :workers

    def initialize(worker_count: 2)
      @queue = Queue.new
      @errors = Queue.new
      @stopped = false
      @workers = worker_count.times.map do
        Thread.new do
          loop do
            job = @queue.pop
            break if job.equal?(:shutdown)

            begin
              job.call
            rescue StandardError => e
              @errors << e
            end
          end
        end
      end
    end

    def submit(&block)
      raise RejectedInput, 'supervisor is shut down' if @stopped

      @queue << block
    end

    def errors
      drained = []
      drained << @errors.pop until @errors.empty?
      drained
    end

    def shutdown(timeout_seconds: 2)
      return if @stopped

      @stopped = true
      @workers.each { @queue << :shutdown }
      deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + timeout_seconds
      @workers.each do |worker|
        remaining = deadline - Process.clock_gettime(Process::CLOCK_MONOTONIC)
        raise CommandTimeout.new(0) if remaining <= 0 || !worker.join(remaining)
      end
      @workers.clear
    end
  end

  module LogRedaction
    SENSITIVE_KEYS = %w[password token access_token refresh_token api_key authorization].freeze
    module_function

    def redact(hash)
      hash.each_with_object({}) do |(key, value), output|
        if SENSITIVE_KEYS.include?(key.to_s.downcase)
          output[key] = '[REDACTED]'
        else
          output[key] = value
        end
      end
    end
  end
end

class Pass7E3SecurityProductionSmoke < Minitest::Test
  def test_dispatcher_allows_only_registered_operation
    dispatcher = Pass7E3::Dispatcher.new('greet' => ->(name) { "hello #{name}" })
    assert_equal 'hello Ruby', dispatcher.call('greet', 'Ruby')
  end

  def test_dispatcher_rejects_unknown_operation
    dispatcher = Pass7E3::Dispatcher.new('greet' => -> { 'hello' })
    assert_raises(Pass7E3::ForbiddenOperation) { dispatcher.call('send', :system, 'id') }
  end

  def test_dispatcher_does_not_invoke_unregistered_handler
    called = false
    dispatcher = Pass7E3::Dispatcher.new('safe' => -> { called = true })
    assert_raises(Pass7E3::ForbiddenOperation) { dispatcher.call('dangerous') }
    refute called
  end

  def test_path_boundary_resolves_file_inside_root
    Dir.mktmpdir do |root|
      File.write(File.join(root, 'data.txt'), 'safe')
      boundary = Pass7E3::ExistingPathBoundary.new(root)
      assert_equal File.realpath(File.join(root, 'data.txt')), boundary.resolve('data.txt')
    end
  end

  def test_path_boundary_rejects_parent_traversal
    Dir.mktmpdir do |root|
      boundary = Pass7E3::ExistingPathBoundary.new(root)
      assert_raises(Pass7E3::RejectedInput) { boundary.resolve('../outside.txt') }
    end
  end

  def test_path_boundary_rejects_absolute_paths
    Dir.mktmpdir do |root|
      boundary = Pass7E3::ExistingPathBoundary.new(root)
      assert_raises(Pass7E3::RejectedInput) { boundary.resolve('/etc/passwd') }
    end
  end

  def test_path_boundary_rejects_symlink_escape
    Dir.mktmpdir do |root|
      Dir.mktmpdir do |outside|
        File.write(File.join(outside, 'secret.txt'), 'not-for-root')
        File.symlink(outside, File.join(root, 'external'))
        boundary = Pass7E3::ExistingPathBoundary.new(root)
        assert_raises(Pass7E3::RejectedInput) { boundary.resolve('external/secret.txt') }
      end
    end
  end

  def test_path_boundary_does_not_claim_nonexistent_path_is_safe
    Dir.mktmpdir do |root|
      boundary = Pass7E3::ExistingPathBoundary.new(root)
      assert_raises(Pass7E3::RejectedInput) { boundary.resolve('new-file.txt') }
    end
  end

  def test_open3_passes_shell_metacharacters_as_literal_argument
    payload = 'hello; puts INJECTED $(echo nope)'
    stdout, _stderr, status = Open3.capture3(
      RbConfig.ruby, '-e', 'STDOUT.write(ARGV.fetch(0))', payload
    )
    assert status.success?
    assert_equal payload, stdout
    refute_includes stdout, "\nINJECTED\n"
  end

  def test_open3_environment_can_be_restricted
    stdout, _stderr, status = Open3.capture3(
      { 'PASS7E3_SAFE' => 'visible', 'PASS7E3_SECRET' => nil },
      RbConfig.ruby,
      '-e',
      'print ENV.fetch("PASS7E3_SAFE"); print ENV.key?("PASS7E3_SECRET")',
      unsetenv_others: true
    )
    assert status.success?
    assert_equal 'visiblefalse', stdout
  end

  def test_open3_child_exit_status_is_checked
    _stdout, _stderr, status = Open3.capture3(RbConfig.ruby, '-e', 'exit 7')
    refute status.success?
    assert_equal 7, status.exitstatus
  end

  def test_yaml_safe_load_accepts_plain_data
    parsed = YAML.safe_load("name: Ruby\ncount: 3\n", permitted_classes: [], aliases: false)
    assert_equal({ 'name' => 'Ruby', 'count' => 3 }, parsed)
  end

  def test_yaml_safe_load_rejects_arbitrary_object_tag
    payload = "--- !ruby/object:Object {}\n"
    assert_raises(Psych::DisallowedClass) do
      YAML.safe_load(payload, permitted_classes: [], aliases: false)
    end
  end

  def test_yaml_safe_load_rejects_aliases_when_disabled
    payload = "---\nbase: &base [a]\ncopy: *base\n"
    assert_raises(Psych::AliasesNotEnabled) do
      YAML.safe_load(payload, permitted_classes: [], aliases: false)
    end
  end

  def test_json_boundary_parses_expected_shape
    boundary = Pass7E3::JsonBoundary.new
    assert_equal({ 'ok' => true }, boundary.parse('{"ok":true}'))
  end

  def test_json_boundary_rejects_oversized_input
    boundary = Pass7E3::JsonBoundary.new(max_bytes: 8)
    assert_raises(Pass7E3::RejectedInput) { boundary.parse('{"long":true}') }
  end

  def test_json_boundary_rejects_excessive_nesting
    boundary = Pass7E3::JsonBoundary.new(max_nesting: 3)
    assert_raises(Pass7E3::RejectedInput) { boundary.parse('{"a":{"b":{"c":{"d":1}}}}') }
  end

  def test_json_boundary_does_not_enable_object_additions
    boundary = Pass7E3::JsonBoundary.new
    value = boundary.parse('{"json_class":"Object","payload":"data"}')
    assert_equal 'Object', value.fetch('json_class')
    assert_instance_of Hash, value
  end

  def test_integer_boundary_accepts_complete_integer
    assert_equal(-42, Pass7E3::IntegerBoundary.new.parse('-42'))
  end

  def test_integer_boundary_rejects_numeric_prefix_with_trailing_text
    assert_raises(Pass7E3::RejectedInput) { Pass7E3::IntegerBoundary.new.parse('42cats') }
  end

  def test_text_boundary_enforces_input_size_before_matching
    boundary = Pass7E3::TextBoundary.new
    assert_raises(Pass7E3::RejectedInput) { boundary.match?(/\A[a-z]+\z/, 'a' * 1_025) }
  end

  def test_text_boundary_rejects_invalid_encoding
    boundary = Pass7E3::TextBoundary.new
    invalid = "\xFF".dup.force_encoding(Encoding::UTF_8)
    assert_raises(Pass7E3::RejectedInput) { boundary.match?(/./, invalid) }
  end

  def test_tempfile_is_removed_after_block
    path = nil
    Tempfile.create('pass7e3') do |file|
      path = file.path
      file.write('sensitive')
      file.flush
      assert File.file?(path)
    end
    refute File.exist?(path)
  end

  def test_tempfile_is_removed_when_block_raises
    path = nil
    assert_raises(RuntimeError) do
      Tempfile.create('pass7e3') do |file|
        path = file.path
        file.write('temporary')
        raise 'expected test failure path'
      end
    end
    refute File.exist?(path)
  end

  def test_tempfile_uses_private_permissions_on_posix
    skip 'POSIX permission assertion only' unless Gem.win_platform? == false

    Tempfile.create('pass7e3') do |file|
      assert_equal 0o600, File.stat(file.path).mode & 0o777
    end
  end

  def test_file_block_form_closes_handle_after_block
    file = nil
    Tempfile.create('pass7e3') do |temp|
      file = temp
      assert_equal 'ok', temp.write('ok').then { 'ok' }
    end
    assert file.closed?
  end

  def test_log_redaction_masks_sensitive_keys
    safe = Pass7E3::LogRedaction.redact(
      'user_id' => 42,
      'access_token' => 'secret-value',
      'password' => 'secret-password'
    )
    assert_equal 42, safe['user_id']
    assert_equal '[REDACTED]', safe['access_token']
    assert_equal '[REDACTED]', safe['password']
    refute_includes safe.values.join(' '), 'secret-value'
  end

  def test_mutex_protects_shared_counter
    mutex = Mutex.new
    counter = 0
    workers = 8.times.map do
      Thread.new do
        500.times { mutex.synchronize { counter += 1 } }
      end
    end
    workers.each(&:value)
    assert_equal 4_000, counter
  end

  def test_queue_delivers_work_without_shared_array_race
    queue = Queue.new
    producer = Thread.new { 10.times { |i| queue << i }; queue << :done }
    values = []
    loop do
      item = queue.pop
      break if item == :done
      values << item
    end
    producer.value
    assert_equal (0...10).to_a, values
  end

  def test_fiber_local_storage_is_not_thread_local_storage
    thread = Thread.current
    thread[:pass7e3_fiber_local] = 'main-fiber'
    thread.thread_variable_set(:pass7e3_thread_local, 'shared-thread-value')
    fiber = Fiber.new { [Thread.current[:pass7e3_fiber_local], Thread.current.thread_variable_get(:pass7e3_thread_local)] }
    observed = fiber.resume
    assert_nil observed[0]
    assert_equal 'shared-thread-value', observed[1]
  ensure
    Thread.current[:pass7e3_fiber_local] = nil
    Thread.current.thread_variable_set(:pass7e3_thread_local, nil)
  end

  def test_atomic_file_boundary_creates_new_file_inside_root
    Dir.mktmpdir do |root|
      boundary = Pass7E3::AtomicFileBoundary.new(root)
      path = boundary.create('new-file.txt', 'content')
      assert_equal 'content', File.read(path)
    end
  end

  def test_atomic_file_boundary_refuses_overwrite
    Dir.mktmpdir do |root|
      target = File.join(root, 'existing.txt')
      File.write(target, 'preserve-me')
      boundary = Pass7E3::AtomicFileBoundary.new(root)
      assert_raises(Pass7E3::RejectedInput) { boundary.create('existing.txt', 'replace') }
      assert_equal 'preserve-me', File.read(target)
    end
  end

  def test_atomic_file_boundary_refuses_symlink_target
    Dir.mktmpdir do |root|
      Dir.mktmpdir do |outside|
        target = File.join(outside, 'secret.txt')
        File.write(target, 'secret')
        File.symlink(target, File.join(root, 'link.txt'))
        boundary = Pass7E3::AtomicFileBoundary.new(root)
        assert_raises(Pass7E3::RejectedInput) { boundary.create('link.txt', 'overwrite') }
        assert_equal 'secret', File.read(target)
      end
    end
  end

  def test_atomic_file_boundary_refuses_symlink_parent
    Dir.mktmpdir do |root|
      Dir.mktmpdir do |outside|
        File.symlink(outside, File.join(root, 'linked-dir'))
        boundary = Pass7E3::AtomicFileBoundary.new(root)
        assert_raises(Pass7E3::RejectedInput) { boundary.create('linked-dir/new.txt', 'x') }
        refute File.exist?(File.join(outside, 'new.txt'))
      end
    end
  end

  def test_bounded_command_returns_stdout_stderr_and_status
    result = Pass7E3::BoundedCommand.new(
      executable: RbConfig.ruby,
      argv: ['-e', 'STDOUT.write("out"); STDERR.write("err"); exit 3'],
      timeout_seconds: 5,
      max_output_bytes: 1024
    ).run
    assert_equal 'out', result.stdout
    assert_equal 'err', result.stderr
    assert_equal 3, result.status.exitstatus
  end

  def test_bounded_command_times_out_and_reaps_process_group
    command = Pass7E3::BoundedCommand.new(
      executable: RbConfig.ruby,
      argv: ['-e', 'STDOUT.sync = true; STDOUT.write(Process.pid.to_s); sleep 30'],
      timeout_seconds: 0.3,
      max_output_bytes: 1024
    )
    error = assert_raises(Pass7E3::CommandTimeout) { command.run }
    assert_operator error.pid, :>, 0
    sleep 0.1
    assert_raises(Errno::ESRCH) { Process.kill(0, -error.pid) }
  end

  def test_bounded_command_enforces_output_limit
    command = Pass7E3::BoundedCommand.new(
      executable: RbConfig.ruby,
      argv: ['-e', 'STDOUT.write("x" * 10000)'],
      timeout_seconds: 5,
      max_output_bytes: 128
    )
    assert_raises(Pass7E3::OutputLimitExceeded) { command.run }
  end

  def test_bounded_command_controls_environment
    result = Pass7E3::BoundedCommand.new(
      executable: RbConfig.ruby,
      argv: ['-e', 'print ENV.fetch("PASS7E3_SAFE"); print ENV.key?("PASS7E3_SECRET")'],
      timeout_seconds: 5,
      max_output_bytes: 1024,
      env: { 'PASS7E3_SAFE' => 'visible' }
    ).run
    assert_equal 'visiblefalse', result.stdout
  end

  def test_bounded_command_escalates_to_kill_when_term_ignored
    command = Pass7E3::BoundedCommand.new(
      executable: RbConfig.ruby,
      argv: ['-e', "trap('TERM') { }; STDOUT.sync = true; STDOUT.write(Process.pid.to_s); sleep 30"],
      timeout_seconds: 0.2,
      max_output_bytes: 1024
    )
    error = assert_raises(Pass7E3::CommandTimeout) { command.run }
    sleep 0.1
    assert_raises(Errno::ESRCH) { Process.kill(0, -error.pid) }
  end

  def test_text_boundary_rejects_oversized_pattern
    boundary = Pass7E3::TextBoundary.new
    pattern = Regexp.new('a' * 257)
    assert_raises(Pass7E3::RejectedInput) { boundary.match?(pattern, 'a') }
  end

  def test_worker_supervisor_surfaces_worker_exception
    supervisor = Pass7E3::WorkerSupervisor.new(worker_count: 2)
    supervisor.submit { raise 'worker boom' }
    supervisor.shutdown(timeout_seconds: 2)
    errors = supervisor.errors
    assert_equal 1, errors.length
    assert_equal 'worker boom', errors.first.message
  end

  def test_worker_supervisor_shutdown_joins_workers
    supervisor = Pass7E3::WorkerSupervisor.new(worker_count: 2)
    values = Queue.new
    20.times { |i| supervisor.submit { values << i } }
    supervisor.shutdown(timeout_seconds: 2)
    collected = []
    collected << values.pop until values.empty?
    assert_equal (0...20).to_a, collected.sort
    assert_empty supervisor.workers
  end
end
