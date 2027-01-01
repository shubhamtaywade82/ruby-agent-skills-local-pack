# frozen_string_literal: true

require 'minitest/autorun'
require 'tmpdir'
require 'tempfile'
require 'open3'
require 'rbconfig'
require 'pathname'
require 'thread'

class Pass7C3P0SecurityRuntimeSmokeTest < Minitest::Test
  class VisibilityExample
    def public_api
      :public
    end

    protected

    def family_api
      :protected
    end

    private

    def internal_api
      :private
    end
  end

  class VisibilityChild < VisibilityExample
    def call_family(other)
      other.family_api
    end
  end

  class DynamicReader
    def initialize(values)
      @values = values
    end

    def method_missing(name, *args)
      key = name.to_s.delete_suffix('?').to_sym
      return @values.fetch(key) if args.empty? && @values.key?(key)

      super
    end

    def respond_to_missing?(name, include_private = false)
      key = name.to_s.delete_suffix('?').to_sym
      @values.key?(key) || super
    end
  end

  class MutableKey
    attr_accessor :value

    def initialize(value)
      @value = value
    end

    def hash
      value.hash
    end

    def eql?(other)
      other.is_a?(self.class) && other.value == value
    end
  end

  def test_private_is_visibility_not_authorization
    object = VisibilityExample.new
    assert_equal :public, object.public_api
    assert_raises(NoMethodError) { object.public_send(:internal_api) }
    assert_equal :private, object.send(:internal_api)
  end

  def test_public_send_can_reach_public_send_method_and_therefore_is_not_an_authorization_boundary
    object = VisibilityExample.new
    assert_equal :private, object.public_send(:send, :internal_api)
  end

  def test_protected_method_is_callable_from_compatible_family_context
    first = VisibilityChild.new
    second = VisibilityChild.new
    assert_equal :protected, first.call_family(second)
    assert_raises(NoMethodError) { first.public_send(:family_api) }
  end

  def test_rescue_standard_error_does_not_swallow_syntax_error
    assert_raises(SyntaxError) do
      begin
        raise SyntaxError, 'not a StandardError'
      rescue StandardError
        flunk 'SyntaxError must not be rescued by StandardError'
      end
    end
  end

  def test_ensure_runs_when_exception_propagates
    cleaned = false
    assert_raises(RuntimeError) do
      begin
        raise 'original failure'
      ensure
        cleaned = true
      end
    end
    assert cleaned
  end

  def test_return_in_ensure_overrides_original_return_value
    method = Class.new do
      def run
        begin
          :body
        ensure
          return :ensure_value
        end
      end
    end.new
    assert_equal :ensure_value, method.run
  end

  def test_block_scoped_tempfile_is_removed_after_block
    path = nil
    Tempfile.create('pass7c3') do |file|
      path = file.path
      file.write('evidence')
      file.flush
      assert File.file?(path)
    end
    refute File.exist?(path)
  end

  def test_tempfile_is_removed_even_when_block_raises
    path = nil
    assert_raises(RuntimeError) do
      Tempfile.create('pass7c3') do |file|
        path = file.path
        raise 'force cleanup'
      end
    end
    refute File.exist?(path)
  end

  def test_expand_path_normalizes_lexical_parent_segments
    Dir.mktmpdir('pass7c3-root') do |root|
      escaped = File.expand_path('../outside.txt', root)
      refute escaped.start_with?(File.expand_path(root) + File::SEPARATOR)
    end
  end

  def test_realpath_resolves_symlink_target_for_existing_path
    Dir.mktmpdir('pass7c3-root') do |root|
      Dir.mktmpdir('pass7c3-outside') do |outside|
        File.write(File.join(outside, 'secret.txt'), 'secret')
        link = File.join(root, 'linked')
        File.symlink(outside, link)
        resolved = File.realpath(File.join(link, 'secret.txt'))
        assert_equal File.realpath(File.join(outside, 'secret.txt')), resolved
        refute resolved.start_with?(File.realpath(root) + File::SEPARATOR)
      end
    end
  end

  def test_tempfile_uses_private_permissions_on_posix
    skip 'POSIX permission assertion' if Gem.win_platform?

    Tempfile.create('pass7c3') do |file|
      assert_equal 0o600, file.stat.mode & 0o777
    end
  end

  def test_open3_argv_keeps_shell_metacharacters_as_literal_argument
    payload = '$(touch SHOULD_NOT_EXIST); echo injected'
    stdout, stderr, status = Open3.capture3(
      RbConfig.ruby,
      '-e',
      'STDOUT.write(ARGV.fetch(0))',
      payload
    )
    assert status.success?
    assert_equal payload, stdout
    assert_equal '', stderr
  end

  def test_open3_returns_exit_status_and_separate_streams
    stdout, stderr, status = Open3.capture3(
      RbConfig.ruby,
      '-e',
      'STDOUT.write("out"); STDERR.write("err"); exit 7'
    )
    assert_equal 'out', stdout
    assert_equal 'err', stderr
    assert_equal 7, status.exitstatus
  end

  def test_dynamic_dispatch_uses_explicit_allowlist
    actions = {
      'publish' => ->(value) { "published:#{value}" },
      'preview' => ->(value) { "preview:#{value}" }
    }
    operation = actions.fetch('publish')
    assert_equal 'published:item-1', operation.call('item-1')
    refute actions.key?('send')
  end

  def test_public_send_respects_visibility_but_not_business_authorization
    object = VisibilityExample.new
    assert_equal :public, object.public_send(:public_api)
    assert_raises(NoMethodError) { object.public_send(:internal_api) }
  end

  def test_method_missing_and_respond_to_missing_agree
    reader = DynamicReader.new(name: 'Ruby')
    assert reader.respond_to?(:name)
    assert_equal 'Ruby', reader.name
    refute reader.respond_to?(:missing_attribute)
    assert_raises(NoMethodError) { reader.missing_attribute }
  end

  def test_dynamic_reader_delegates_unknown_methods_to_super
    reader = DynamicReader.new(name: 'Ruby')
    assert_raises(NoMethodError) { reader.unknown_method }
  end

  def test_trusted_eval_executes_in_explicit_binding
    multiplier = 3
    result = eval('multiplier * 4', binding, 'trusted_rule_expression.rb', 1)
    assert_equal 12, result
  end

  def test_define_method_captures_lexical_value_without_eval
    prefix = 'hello'
    klass = Class.new do
      define_method(:greet) { |name| "#{prefix}, #{name}" }
    end
    assert_equal 'hello, Ruby', klass.new.greet('Ruby')
  end

  def test_instance_eval_changes_self_context
    object = Object.new
    object.instance_variable_set(:@value, 42)
    assert_equal 42, object.instance_eval { @value }
  end

  def test_thread_value_propagates_worker_exception
    worker = Thread.new { raise 'worker failed' }
    worker.report_on_exception = false
    error = assert_raises(RuntimeError) { worker.value }
    assert_equal 'worker failed', error.message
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

  def test_queue_transfers_work_between_threads
    queue = Queue.new
    producer = Thread.new { queue << :message }
    consumer = Thread.new { queue.pop }
    assert_equal :message, consumer.value
    producer.value
  end

  def test_thread_current_bracket_storage_is_fiber_local
    Thread.current[:pass7c3_value] = :thread_fiber_value
    Thread.current.thread_variable_set(:pass7c3_shared, :thread_value)
    fiber_values = Fiber.new do
      [Thread.current[:pass7c3_value], Thread.current.thread_variable_get(:pass7c3_shared)]
    end.resume
    assert_nil fiber_values[0]
    assert_equal :thread_value, fiber_values[1]
  ensure
    Thread.current[:pass7c3_value] = nil
    Thread.current.thread_variable_set(:pass7c3_shared, nil)
  end

  def test_mutable_references_are_shared_on_assignment
    original = ['before']
    alias_ref = original
    alias_ref << 'after'
    assert_equal ['before', 'after'], original
  end

  def test_dup_is_shallow
    original = [{ name: 'Ruby' }]
    copy = original.dup
    copy.first[:name] = 'Rails'
    assert_equal 'Rails', original.first[:name]
  end

  def test_freeze_is_shallow
    object = Object.new
    object.instance_variable_set(:@items, [])
    object.freeze
    object.instance_variable_get(:@items) << :still_mutable
    assert_equal [:still_mutable], object.instance_variable_get(:@items)
  end

  def test_dup_and_clone_differ_for_frozen_state
    original = ['value'].freeze
    refute original.dup.frozen?
    assert original.clone.frozen?
  end

  def test_mutating_hash_key_equality_state_breaks_lookup_contract
    key = MutableKey.new('before')
    lookup = { key => :stored }
    # >8 entries force st_table so lookup checks full hash, not 8-bit ar_table tag.
    8.times { |i| lookup[:"pad_#{i}"] = i }
    key.value = 'after'
    assert_nil lookup[key]
  end

  def test_mutating_shared_state_is_separate_from_string_mutation_contract
    value = +'ruby'
    alias_value = value
    alias_value.upcase!
    assert_equal 'RUBY', value
  end
end
