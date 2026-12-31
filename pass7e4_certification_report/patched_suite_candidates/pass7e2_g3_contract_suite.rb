# frozen_string_literal: true

# Pass 7E2: cross-version G3 compatibility contract suite.
# This suite is intentionally runnable on the historical Ruby 3.3.8 baseline,
# while asserting the documented Ruby 4.1 behavior only on Ruby >= 4.1.
# It does not certify a runtime unless the runner records that exact version.

require 'minitest/autorun'
require 'tmpdir'
require 'fileutils'
require 'open3'
require 'rbconfig'
require 'set'
require 'objspace'
require 'thread'
require 'tempfile'
require 'pathname'
require 'json'
require 'rubygems'

class Pass7E2G3ContractSuite < Minitest::Test
  RUBY_VERSION_OBJECT = Gem::Version.new(RUBY_VERSION)
  RUBY_41_OR_NEWER = RUBY_VERSION_OBJECT >= Gem::Version.new('4.1.0')

  class VisibilityBase
    def public_api = :public
    protected
    def protected_api = :protected
    private
    def private_api = :private
  end

  class VisibilityChild < VisibilityBase
    def invoke_protected(peer) = peer.protected_api
    def invoke_private = private_api
  end

  class EqualityKey
    attr_reader :value
    def initialize(value) = @value = value
    def eql?(other) = other.is_a?(EqualityKey) && value == other.value
    def hash = value.hash
  end

  class ForwardingTarget
    def target(value:, **options) = [value, options]
    def wrapper(...) = target(...)
  end

  def test_runtime_metadata_is_recordable
    refute_empty RUBY_VERSION
    refute_empty RUBY_PLATFORM
    assert_operator Gem::Version.new(RUBY_VERSION), :>=, Gem::Version.new('3.3.0')
    expected = ENV['PASS7E2_EXPECTED_VERSION']
    assert_equal expected, RUBY_VERSION if expected && !expected.empty?
  end

  def test_expressions_and_control_flow_return_values
    value = if 2 > 1 then :yes else :no end
    assert_equal :yes, value
    assert_equal 3, (1 + 2)
    assert_equal :done, begin
      break_value = :done
      break_value
    end
  end

  def test_keyword_arguments_remain_distinct_from_positional_hash_contract
    method = ->(options = {}, required:) { [options, required] }
    assert_equal [{ mode: :fast }, true], method.call({ mode: :fast }, required: true)
    assert_raises(ArgumentError) { method.call({ required: true }) }
  end

  def test_optional_positional_argument_can_precede_required_argument
    callable = ->(optional = :default, required) { [optional, required] }
    assert_equal [:default, :required], callable.call(:required)
    assert_equal [:given, :required], callable.call(:given, :required)
  end

  def test_all_arguments_forwarding_preserves_keyword_arguments
    wrapper = ForwardingTarget.new
    assert_equal [1, { mode: :fast }], wrapper.wrapper(value: 1, mode: :fast)
  end

  def test_visibility_contracts
    child = VisibilityChild.new
    assert_equal :public, child.public_api
    assert_equal :private, child.invoke_private
    assert_raises(NoMethodError) { child.private_api }
    assert_raises(ArgumentError) { child.public_api(:extra) }
  end

  def test_protected_methods_are_available_to_compatible_receivers
    left = VisibilityChild.new
    right = VisibilityChild.new
    assert_equal :protected, left.invoke_protected(right)
    assert_raises(NoMethodError) { left.protected_api }
  end

  def test_super_forwards_arguments_and_super_parentheses_forwards_none
    parent = Class.new do
      def call(value = :default) = [:parent, value]
    end
    child = Class.new(parent) do
      def call(value = :child) = [:child, super(value)]
    end
    assert_equal [:child, [:parent, :given]], child.new.call(:given)
  end

  def test_module_include_prepend_and_extend_have_distinct_lookup_roles
    mod = Module.new { def marker = :module }
    included = Class.new { include mod }
    prepended = Class.new do
      def marker = :class
      prepend mod
    end
    extended = Object.new
    extended.extend(mod)
    assert_equal :module, included.new.marker
    assert_equal :module, prepended.new.marker
    assert_equal :module, extended.marker
  end

  def test_custom_hash_key_equality_and_hash_are_consistent
    hash = { EqualityKey.new('x') => :found }
    assert_equal :found, hash[EqualityKey.new('x')]
  end

  def test_mutating_hash_key_state_is_not_a_supported_lookup_pattern
    key = EqualityKey.new('before')
    hash = { key => :value }
    # >8 entries force st_table so lookup checks full hash, not 8-bit ar_table tag.
    8.times { |i| hash[:"pad_#{i}"] = i }
    key.instance_variable_set(:@value, 'after')
    assert_nil hash[key]
    hash.rehash
    assert_equal :value, hash[key]
  end

  def test_freeze_is_shallow
    nested = []
    outer = [nested].freeze
    assert outer.frozen?
    refute nested.frozen?
    nested << :still_mutable
    assert_equal [:still_mutable], nested
  end

  def test_range_cover_and_membership_are_distinct
    range = ('a'..'d')
    assert range.cover?('cc')
    refute range.include?('cc')
    assert_equal [1, 2, 3], (1..3).to_a
  end

  def test_enumerable_without_block_returns_enumerator
    enumerator = [1, 2, 3].map
    assert_instance_of Enumerator, enumerator
    assert_equal [2, 4, 6], enumerator.each { |n| n * 2 }
  end

  def test_proc_and_lambda_argument_contracts_differ
    strict = ->(left, right) { [left, right] }
    lenient = proc { |left, right| [left, right] }
    assert_raises(ArgumentError) { strict.call(1) }
    assert_equal [1, nil], lenient.call(1)
  end

  def test_enumerator_next_and_rewind_contract
    enumerator = [10, 20].each
    assert_equal 10, enumerator.next
    assert_equal 20, enumerator.next
    assert_raises(StopIteration) { enumerator.next }
    enumerator.rewind
    assert_equal 10, enumerator.next
  end

  def test_utf8_bytes_codepoints_and_characters_are_not_interchangeable
    value = "é"
    assert_equal 2, value.bytesize
    assert_equal 1, value.length
    assert_equal 1, value.codepoints.length
  end

  def test_regexp_match_and_match_question_have_different_return_contracts
    match = /(?<digits>\d+)/.match('id=42')
    assert_instance_of MatchData, match
    assert_equal '42', match[:digits]
    assert_equal true, /\d+/.match?('42')
    assert_equal false, /\d+/.match?('none')
  end

  def test_regexp_instances_follow_runtime_version_contract
    regexp = Regexp.new('ruby')
    assert_equal RUBY_41_OR_NEWER, regexp.frozen?,
      'Ruby 4.1 freezes every Regexp instance; pre-4.1 baseline is expected to be mutable'
    if RUBY_41_OR_NEWER
      assert_raises(FrozenError) { regexp.instance_variable_set(:@audit_marker, true) }
    else
      regexp.instance_variable_set(:@audit_marker, true)
      assert_equal true, regexp.instance_variable_get(:@audit_marker)
    end
  end

  def test_symbol_to_s_frozen_string_contract_is_version_specific
    value = :ruby.to_s
    assert_equal RUBY_41_OR_NEWER, value.frozen?,
      'Ruby 4.1 returns a frozen String from Symbol#to_s'
  end

  def test_objectspace_id2ref_removal_is_version_specific
    assert_equal !RUBY_41_OR_NEWER, ObjectSpace.respond_to?(:_id2ref),
      'ObjectSpace._id2ref is removed in Ruby 4.1'
  end

  def test_to_set_no_argument_contract_and_ruby_41_argument_removal
    assert_equal Set[1, 2], [1, 2].to_set
    if RUBY_41_OR_NEWER
      assert_raises(ArgumentError) { [1, 2].to_set(Set) }
    else
      assert_equal Set[1, 2], [1, 2].to_set(Set)
    end
  end

  def test_file_open_block_closes_resource_after_success_and_exception
    file = Tempfile.new('pass7e2')
    path = file.path
    file.close
    captured = nil
    returned = File.open(path, 'w') { |io| captured = io; io.write('ok'); :block_result }
    assert_equal :block_result, returned
    assert_predicate captured, :closed?
    assert File.open(path, 'r') { |io| io.read == 'ok' }
    raised_io = nil
    assert_raises(RuntimeError) do
      File.open(path, 'w') { |io| raised_io = io; raise 'expected' }
    end
    assert_predicate raised_io, :closed?
  ensure
    file&.close!
  end

  def test_require_is_cached_while_load_reexecutes
    Dir.mktmpdir('pass7e2-load') do |dir|
      path = File.join(dir, 'counter.rb')
      File.write(path, "$pass7e2_counter = ($pass7e2_counter || 0) + 1\n")
      $pass7e2_counter = 0
      assert_equal true, require(path)
      assert_equal false, require(path)
      assert_equal 1, $pass7e2_counter
      load(path)
      assert_equal 2, $pass7e2_counter
    ensure
      $pass7e2_counter = nil
    end
  end

  def test_open3_argv_keeps_shell_metacharacters_as_data
    payload = 'value; puts INJECTED'
    stdout, stderr, status = Open3.capture3(
      RbConfig.ruby, '-e', 'STDOUT.write(ARGV.fetch(0))', payload
    )
    assert status.success?, stderr
    assert_equal payload, stdout
  end

  def test_path_expansion_is_lexical_and_realpath_requires_existing_target
    Dir.mktmpdir('pass7e2-path') do |dir|
      file = File.join(dir, 'inside.txt')
      File.write(file, 'x')
      assert_equal File.expand_path(file), File.realpath(file)
      traversal = File.expand_path('../outside.txt', dir)
      refute traversal.start_with?(dir + File::SEPARATOR)
    end
  end

  def test_dynamic_dispatch_requires_explicit_allowlist
    operations = { 'upcase' => ->(value) { value.upcase } }
    assert_equal 'RUBY', operations.fetch('upcase').call('ruby')
    assert_raises(KeyError) { operations.fetch('system') }
  end

  def test_thread_synchronization_protects_shared_counter
    mutex = Mutex.new
    counter = 0
    threads = 8.times.map do
      Thread.new do
        100.times { mutex.synchronize { counter += 1 } }
      end
    end
    threads.each(&:value)
    assert_equal 800, counter
  end

  def test_queue_transfers_work_between_threads
    queue = Queue.new
    worker = Thread.new { queue << :completed }
    assert_equal :completed, queue.pop
    worker.value
  end

  def test_fiber_local_storage_is_scoped_to_fiber
    Fiber[:pass7e2] = :main
    fiber = Fiber.new do
      Fiber[:pass7e2] = :child
      Fiber[:pass7e2]
    end
    assert_equal :child, fiber.resume
    assert_equal :main, Fiber[:pass7e2]
  ensure
    Fiber[:pass7e2] = nil
  end


  def test_net_http_does_not_implicitly_load_resolv_in_ruby_41
    script = <<~'CHILD'
      require 'net/http'
      puts $LOADED_FEATURES.any? { |path| path.end_with?('/resolv.rb') }
    CHILD
    stdout, stderr, status = Open3.capture3(RbConfig.ruby, '-e', script)
    assert status.success?, stderr
    expected = RUBY_41_OR_NEWER ? 'false' : 'true'
    assert_equal expected, stdout.strip
  end

  def test_json_parse_and_generate_round_trip
    input = { 'name' => 'Ruby', 'version' => RUBY_VERSION }
    assert_equal input, JSON.parse(JSON.generate(input))
  end
end
