# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"
require "fileutils"
require "date"
require "set"
require "stringio"

class Pass7C5CanonicalRulesTest < Minitest::Test
  def test_call_001_optional_block_and_enumerator_contract
    define_singleton_method(:collect_items) do |items, &block|
      return enum_for(:collect_items, items) unless block
      items.each(&block)
      items
    end

    enum = collect_items([1, 2])
    assert_instance_of Enumerator, enum
    result = collect_items([1, 2]) { |item| item * 10 }
    assert_equal [1, 2], result
    assert_raises(LocalJumpError) { Class.new { def run; yield 1; end }.new.run }
  end

  def test_call_001_yield_values_and_block_result_are_not_iterator_result
    values = []
    receiver = [1, 2]
    receiver.each { |value| values << value * 2 }
    assert_equal [2, 4], values
    assert_same receiver, receiver.each { |value| value }
  end

  def test_call_002_lambda_and_proc_have_different_arity_contracts
    strict = ->(a, b) { [a, b] }
    lenient = proc { |a, b| [a, b] }
    assert_raises(ArgumentError) { strict.call(1) }
    assert_equal [1, nil], lenient.call(1)
  end

  def test_call_002_lambda_return_is_local
    invoke = -> { return :inside }
    assert_equal :inside, invoke.call
    assert_equal :after, :after
  end

  def test_call_002_proc_closes_over_lexical_binding
    make_counter = lambda do
      value = 0
      proc { value += 1 }
    end
    counter = make_counter.call
    assert_equal 1, counter.call
    assert_equal 2, counter.call
  end

  def test_call_002_proc_with_expired_non_local_return_raises
    captured = build_nonlocal_return_proc
    assert_raises(LocalJumpError) { captured.call }
  end

  def test_call_003_method_is_bound_to_its_receiver
    value = "ruby"
    callable = value.method(:upcase)
    assert_equal "RUBY", callable.call
    assert_same value, callable.receiver
  end

  def test_call_003_unbound_method_requires_compatible_receiver
    klass = Class.new { def value; :ok; end }
    other = Class.new
    unbound = klass.instance_method(:value)
    assert_equal :ok, unbound.bind(klass.new).call
    assert_raises(TypeError) { unbound.bind(other.new) }
  end

  def test_call_003_symbol_to_proc_dispatches_method
    assert_equal ["A", "B"], %w[a b].map(&:upcase)
  end

  def test_call_004_enumerable_collection_contract
    collection = Class.new do
      include Enumerable
      def each
        return enum_for(__method__) unless block_given?
        [1, 2, 3].each { |value| yield value }
        self
      end
    end.new

    assert_same collection, collection.each { |_value| }
    assert_equal [2, 4, 6], collection.map { |value| value * 2 }
    assert_equal [1, 2], collection.take(2)
  end

  def test_call_004_each_without_block_returns_enumerator
    enum = [1, 2].each
    assert_instance_of Enumerator, enum
    assert_equal [1, 2], enum.to_a
  end

  def test_call_005_external_iteration_is_stateful_and_rewindable
    enum = [10, 20].each
    assert_equal 10, enum.next
    assert_equal 20, enum.next
    assert_raises(StopIteration) { enum.next }
    enum.rewind
    assert_equal 10, enum.next
  end

  def test_call_005_lazy_pipeline_can_be_bounded
    stream = (1..).lazy.map { |n| n * 2 }
    assert_equal [2, 4, 6], stream.take(3).force
  end

  def test_data_001_scalar_value_types_are_distinct
    assert_instance_of Integer, 3
    assert_instance_of Rational, Rational(1, 3)
    assert_instance_of Float, 0.1
    refute_equal :name, "name"
    assert_nil nil
  end

  def test_data_002_strict_conversion_differs_from_permissive_coercion
    assert_equal 12, "12".to_i
    assert_equal 12, Integer("12")
    assert_raises(ArgumentError) { Integer("12cats") }
  end

  def test_data_002_non_raising_integer_conversion_is_explicit
    assert_nil Integer("12cats", exception: false)
    assert_equal 12, Integer("12", exception: false)
  end

  def test_data_003_bang_string_method_can_return_nil_when_unchanged
    changed = +"ruby"
    unchanged = +"Ruby"
    assert_equal "Ruby", changed.capitalize!
    assert_nil unchanged.capitalize!
  end

  def test_data_003_mutation_of_frozen_string_raises
    value = "ruby".freeze
    assert_raises(FrozenError) { value << "!" }
  end

  def test_data_004_utf8_bytes_codepoints_and_graphemes_are_distinct
    value = "é"
    assert_equal 2, value.bytesize
    assert_equal 1, value.length
    assert_equal [233], value.codepoints
    family = "👨‍👩‍👧‍👦"
    assert_equal 1, family.scan(/\X/).length
    assert_operator family.bytesize, :>, family.length
  end

  def test_data_004_force_encoding_relabels_instead_of_transcoding
    raw = "\xE9".b
    relabeled = raw.dup.force_encoding("UTF-8")
    refute relabeled.valid_encoding?
  end

  def test_data_005_date_is_calendar_day_and_time_is_instant
    day = Date.new(2026, 12, 29)
    next_day = day + 1
    instant = Time.utc(2026, 12, 29, 12, 0, 0)
    assert_equal Date.new(2026, 12, 30), next_day
    assert_instance_of Time, instant
    assert_equal 86_400, (instant + 86_400) - instant
  end

  def test_data_005_time_arithmetic_returns_elapsed_seconds_between_instants
    first = Time.utc(2026, 1, 1, 0, 0, 0)
    second = Time.utc(2026, 1, 1, 1, 0, 0)
    assert_equal 3600, second - first
  end

  def test_data_006_hash_uses_eql_and_hash_contract
    hash = { 1 => :integer, 1.0 => :float }
    assert_equal 2, hash.size
    assert_equal :integer, hash[1]
    assert_equal :float, hash[1.0]
  end

  def test_data_006_mutable_array_defaults_should_be_distinct_with_block
    values = Array.new(2) { [] }
    values[0] << :x
    assert_equal [[:x], []], values
  end

  def test_data_006_range_endpoint_semantics
    assert_equal [1, 2, 3], (1..3).to_a
    assert_equal [1, 2], (1...3).to_a
    assert_equal false, (1...3).include?(3)
  end

  def test_data_006_set_is_for_uniqueness_not_order
    values = Set.new([3, 1, 3, 2])
    assert_equal 3, values.size
    assert_equal Set[1, 2, 3], values
  end

  def test_data_007_match_and_match_question_mark_contracts
    pattern = /(?<word>[a-z]+)/
    match = pattern.match("ruby 4")
    assert_instance_of MatchData, match
    assert_equal "ruby", match[:word]
    assert_equal true, pattern.match?("ruby")
    assert_equal false, pattern.match?("123")
  end

  def test_data_007_match_question_mark_does_not_replace_match_global
    /before/.match("before")
    previous = $~
    assert_equal true, /after/.match?("after")
    assert_same previous, $~
  end

  def test_data_007_anchors_distinguish_whole_string_from_line
    assert_nil(/\Afoo\z/.match("foo\nbar"))
    refute_nil(/^foo/.match("foo\nbar"))
  end

  def test_data_008_scan_capture_shape_depends_on_groups
    assert_equal %w[a1 b2], "a1 b2".scan(/[a-z]\d/)
    assert_equal [["a", "1"], ["b", "2"]], "a1 b2".scan(/([a-z])(\d)/)
  end

  def test_data_008_sub_and_gsub_have_distinct_replacement_scope
    value = "red red"
    assert_equal "blue red", value.sub("red", "blue")
    assert_equal "blue blue", value.gsub("red", "blue")
  end

  def test_io_001_load_reexecutes_and_require_caches
    Dir.mktmpdir do |dir|
      feature = File.join(dir, "sample_feature.rb")
      File.write(feature, "$pass7c5_load_count = ($pass7c5_load_count || 0) + 1\n")
      $pass7c5_load_count = 0
      load feature
      load feature
      assert_equal 2, $pass7c5_load_count

      $pass7c5_load_count = 0
      $LOAD_PATH.unshift(dir)
      begin
        require "sample_feature"
        require "sample_feature"
        assert_equal 1, $pass7c5_load_count
      ensure
        $LOAD_PATH.delete(dir)
        $LOADED_FEATURES.delete_if { |path| path.end_with?("/sample_feature.rb") }
        $pass7c5_load_count = nil
      end
    end
  end

  def test_io_002_block_scoped_file_open_closes_after_exception
    Dir.mktmpdir do |dir|
      path = File.join(dir, "sample.txt")
      captured = nil
      assert_raises(RuntimeError) do
        File.open(path, "w") do |file|
          captured = file
          file.write("data")
          raise "expected"
        end
      end
      assert captured.closed?
      assert_equal "data", File.read(path)
    end
  end

  def test_io_002_gets_returns_nil_at_eof
    io = StringIO.new("one\n")
    assert_equal "one\n", io.gets
    assert_nil io.gets
  end

  def test_runtime_002_module_callbacks_have_distinct_events
    events = []
    mod = Module.new do
      define_singleton_method(:included) { |_base| events << :included }
      define_singleton_method(:extended) { |_object| events << :extended }
    end
    klass = Class.new { include mod }
    object = Object.new
    object.extend(mod)
    assert_equal [:included, :extended], events
    assert_includes klass.ancestors, mod
    assert_includes object.singleton_class.ancestors, mod
  end

  def test_runtime_002_inherited_and_method_added_hooks_receive_expected_events
    events = []
    parent = Class.new do
      define_singleton_method(:inherited) { |subclass| events << [:inherited, subclass] }
      define_singleton_method(:method_added) { |name| events << [:method_added, name] }
    end
    child = Class.new(parent)
    parent.class_eval { def new_method; :ok; end }
    assert_equal [:inherited, child], events[0]
    assert_equal [:method_added, :new_method], events[1]
  end

  def test_runtime_003_reflection_respects_visibility_queries
    klass = Class.new do
      def public_api; end
      protected
      def protected_api; end
      private
      def private_api; end
    end
    object = klass.new
    assert_includes object.public_methods, :public_api
    assert_includes object.protected_methods, :protected_api
    assert_includes object.private_methods, :private_api
    refute_includes object.methods, :private_api
  end

  def test_runtime_003_method_and_ancestor_reflection
    klass = Class.new { def run; :ok; end }
    method = klass.new.method(:run)
    assert_equal klass, method.owner
    assert_includes klass.ancestors, Object
    assert_instance_of UnboundMethod, klass.instance_method(:run)
  end

  def test_runtime_003_constant_query_can_be_non_inherited
    parent = Class.new
    parent.const_set(:TOKEN, :parent)
    child = Class.new(parent)
    assert_equal true, child.const_defined?(:TOKEN)
    assert_equal false, child.const_defined?(:TOKEN, false)
  end

  def test_runtime_005_caller_locations_return_structured_locations
    location = caller_locations(0, 1).first
    assert_instance_of Thread::Backtrace::Location, location
    assert_kind_of String, location.path
    assert_kind_of String, location.label
  end

  def test_runtime_005_exception_has_structured_backtrace_locations
    error = begin
      raise ArgumentError, "invalid"
    rescue ArgumentError => exception
      exception
    end
    assert_kind_of Array, error.backtrace_locations
    assert_kind_of Thread::Backtrace::Location, error.backtrace_locations.first
  end
  def build_nonlocal_return_proc
    proc { return :outside }
  end

end
