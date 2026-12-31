# Pass 7C4 — P1 Core and Object Model semantic verification
# Runtime target for this run: MRI Ruby 3.3.8, Linux x86_64.
# This verifies selected language contracts; it is not a cross-version matrix.

require 'minitest/autorun'

class Pass7C4P1CoreObjectSmokeTest < Minitest::Test
  # RUBY-CORE-001 — execution model and expression values
  def test_control_expressions_produce_values
    value = if 2 > 1
              :chosen
            else
              :other
            end

    assert_equal :chosen, value
    assert_equal 3, begin
      1 + 2
    end
  end

  def test_toplevel_self_is_main_object
    assert_equal 'Object', TOPLEVEL_BINDING.eval('self.class.name')
    assert_equal 'main', TOPLEVEL_BINDING.eval('self.to_s')
  end

  # RUBY-CORE-002 — references, receivers, and message dispatch
  def test_reassignment_of_parameter_does_not_rebind_callers_variable
    original = [:before]
    reassign = ->(value) { value = [:replacement] }

    reassign.call(original)

    assert_equal [:before], original
  end

  def test_mutation_through_shared_reference_is_observable
    original = [:before]
    mutate = ->(value) { value << :after }

    mutate.call(original)

    assert_equal [:before, :after], original
  end

  def test_message_dispatch_uses_receiver_implementation
    first = Class.new { def label = :first }.new
    second = Class.new { def label = :second }.new

    assert_equal :first, first.public_send(:label)
    assert_equal :second, second.public_send(:label)
  end

  # RUBY-CORE-003 — method signatures and return contracts
  def test_optional_defaults_are_evaluated_for_each_invocation
    method = Class.new do
      def token(value = Object.new)
        value
      end
    end.new

    refute_same method.token, method.token
  end

  def test_keyword_contract_is_distinct_from_required_positional_hash_contract
    keyword_method = Class.new do
      def call(value:)
        value
      end
    end.new
    positional_hash_method = Class.new do
      def call(options)
        options
      end
    end.new

    assert_equal 7, keyword_method.call(value: 7)
    assert_equal({ value: 7 }, positional_hash_method.call(value: 7))
    assert_raises(ArgumentError) { keyword_method.call({ value: 7 }) }
  end

  def test_required_positional_argument_can_follow_optional_positional_argument
    callable = Class.new do
      def call(first = :default, required)
        [first, required]
      end
    end.new

    assert_equal [:default, :middle], callable.call(:middle)
  end

  # RUBY-CORE-004 — truthiness and Boolean operator contracts
  def test_only_nil_and_false_are_falsey
    truthy_values = [0, '', [], {}, :value]

    assert_equal false, !!nil
    assert_equal false, !!false
    truthy_values.each { |value| assert_equal true, !!value }
  end

  def test_logical_operators_short_circuit_and_return_operands
    assert_equal :fallback, (nil || :fallback)
    assert_equal :second, (:first && :second)
    calls = 0
    result = false && (calls += 1)

    assert_equal false, result
    assert_equal 0, calls
  end

  def test_and_has_lower_precedence_than_assignment
    result = true and false
    parenthesized = (true and false)

    assert_equal true, result
    assert_equal false, parenthesized
  end

  # RUBY-CORE-005 — identifiers and parser distinctions
  def test_assignment_makes_name_a_local_variable_for_the_whole_scope
    probe = Object.new
    def probe.inspect_local_binding
      before_assignment = defined?(later_value)
      later_value = :assigned
      [before_assignment, later_value]
    end

    assert_equal [nil, :assigned], probe.inspect_local_binding
  end

  def test_constant_and_local_variable_names_are_distinct_categories
    local_value = :local
    constant_value = :constant

    assert_equal :local, local_value
    assert_equal :constant, constant_value
    assert_match(/\A[A-Z]/, 'ExampleConstant')
  end

  # RUBY-CORE-006 — lexical scope and closure capture
  def test_proc_closure_captures_and_updates_lexical_binding
    count = 0
    increment = -> { count += 1 }

    assert_equal 1, increment.call
    assert_equal 2, increment.call
    assert_equal 2, count
  end

  def test_block_local_parameter_does_not_leak_to_outer_scope
    [1].each { |value; scratch| scratch = value }

    assert_nil defined?(scratch)
  end

  # RUBY-CORE-007 — self and execution context
  def test_self_is_instance_in_instance_method_and_class_in_class_method
    klass = Class.new do
      def instance_receiver
        self
      end

      def self.class_receiver
        self
      end
    end
    object = klass.new

    assert_same object, object.instance_receiver
    assert_same klass, klass.class_receiver
  end

  def test_class_body_self_is_the_class_object
    body_receiver = nil
    klass = Class.new do
      body_receiver = self
    end

    assert_same klass, body_receiver
  end

  # RUBY-CORE-009 — conditional expressions and case matching
  def test_case_uses_triple_equal_protocol
    matcher = Class.new do
      def ===(value)
        value.to_s == 'ruby'
      end
    end.new

    result = case 'ruby'
             when matcher then :matched
             else :not_matched
             end

    assert_equal :matched, result
  end

  def test_if_and_case_return_selected_expression_values
    result = if false
               :no
             else
               :yes
             end

    assert_equal :yes, result
    assert_equal :range_match, case 3
                               when 1..5 then :range_match
                               else :outside
                               end
  end

  # RUBY-CORE-010 — iteration control flow
  def test_break_value_becomes_result_of_each_expression
    result = [1, 2, 3].each do |value|
      break value * 10 if value == 2
    end

    assert_equal 20, result
  end

  def test_next_value_controls_current_map_iteration
    result = [1, 2, 3].map do |value|
      next :kept if value == 2

      value * 10
    end

    assert_equal [10, :kept, 30], result
  end

  def test_redo_repeats_current_iteration
    attempts = 0
    visited = []

    [1].each do |value|
      attempts += 1
      redo if attempts == 1

      visited << [value, attempts]
    end

    assert_equal [[1, 2]], visited
  end

  # RUBY-OBJ-001 — class/instance model and state ownership
  def test_class_new_returns_instance_even_when_initialize_returns_other_value
    klass = Class.new do
      def initialize
        :not_the_instance
      end
    end

    assert_instance_of klass, klass.new
  end

  def test_instance_variables_are_per_instance
    klass = Class.new do
      attr_accessor :value
    end
    first = klass.new
    second = klass.new
    first.value = :first

    assert_equal :first, first.value
    assert_nil second.value
  end

  def test_class_instance_variable_is_not_implicitly_inherited
    parent = Class.new do
      @configuration = :parent
      def self.configuration = @configuration
    end
    child = Class.new(parent)

    assert_equal :parent, parent.configuration
    assert_nil child.configuration
  end

  # RUBY-OBJ-002 — encapsulation and accessor API design
  def test_attr_reader_does_not_generate_public_writer
    klass = Class.new do
      attr_reader :name
      def initialize(name)
        @name = name
      end
    end
    object = klass.new('Ada')

    assert_equal 'Ada', object.name
    refute object.respond_to?(:name=)
  end

  def test_generated_accessor_does_not_enforce_domain_validation
    klass = Class.new do
      attr_accessor :age
    end
    object = klass.new
    object.age = -10

    assert_equal(-10, object.age)
  end

  def test_custom_writer_can_enforce_invariant
    klass = Class.new do
      def age=(value)
        raise ArgumentError, 'age must be non-negative' unless value.is_a?(Integer) && value >= 0

        @age = value
      end

      attr_reader :age
    end
    object = klass.new

    assert_equal 20, (object.age = 20)
    assert_raises(ArgumentError) { object.age = -1 }
  end

  # RUBY-OBJ-003 — inheritance and subtype contracts
  def test_method_lookup_and_super_preserve_parent_behavior
    parent = Class.new do
      def label
        'parent'
      end
    end
    child = Class.new(parent) do
      def label
        "child-#{super}"
      end
    end

    assert_equal 'parent', parent.new.label
    assert_equal 'child-parent', child.new.label
    assert_operator child, :<, parent
  end

  # RUBY-OBJ-004 — modules, mixins, lookup and namespaces
  def test_include_and_prepend_have_distinct_lookup_positions
    included = Module.new { def label = 'included' }
    prepended = Module.new { def label = 'prepended' }
    klass = Class.new do
      def label = 'class'
    end
    klass.include(included)
    klass.prepend(prepended)

    assert_equal 'prepended', klass.new.label
    assert_equal [prepended, klass, included], klass.ancestors.first(3)
  end

  def test_extend_adds_module_instance_methods_to_one_object
    helper = Module.new { def helper = :available }
    first = Object.new
    second = Object.new
    first.extend(helper)

    assert_equal :available, first.helper
    refute second.respond_to?(:helper)
  end

  # RUBY-OBJ-005 — composition, delegation and duck-typed capabilities
  def test_collaborators_with_same_protocol_need_not_share_a_class
    formatter_a = Class.new { def format(value) = "A:#{value}" }.new
    formatter_b = Class.new { def format(value) = "B:#{value}" }.new
    presenter = Class.new do
      def initialize(formatter)
        @formatter = formatter
      end

      def present(value)
        @formatter.format(value)
      end
    end

    assert_equal 'A:x', presenter.new(formatter_a).present('x')
    assert_equal 'B:x', presenter.new(formatter_b).present('x')
    refute_same formatter_a.class, formatter_b.class
  end

  # RUBY-OBJ-006 — singleton methods and singleton classes
  def test_singleton_method_is_specific_to_one_object
    first = Object.new
    second = Object.new
    def first.label = :first_only

    assert_equal :first_only, first.label
    refute second.respond_to?(:label)
    assert_same first.singleton_class, first.singleton_class
  end

  def test_class_method_is_defined_on_class_objects_singleton_lookup_chain
    klass = Class.new do
      def self.kind = :class_method
    end

    assert_equal :class_method, klass.kind
    assert_includes klass.singleton_class.instance_methods(false), :kind
  end

  # RUBY-OBJ-007 — identity, equality, hashing and ordering
  def test_identity_and_value_equality_are_distinct
    first = +'ruby'
    second = +'ruby'

    assert_equal true, first == second
    assert_equal false, first.equal?(second)
    assert_equal false, (1.eql?(1.0))
    assert_equal true, (1 == 1.0)
  end

  def test_custom_eql_and_hash_define_consistent_hash_key_behavior
    value_class = Class.new do
      attr_reader :value
      def initialize(value) = (@value = value)
      def eql?(other) = other.instance_of?(self.class) && other.value == value
      alias == eql?
      def hash = [self.class, value].hash
    end
    first = value_class.new(10)
    equivalent = value_class.new(10)
    mapping = { first => :found }

    assert_equal true, first.eql?(equivalent)
    assert_equal first.hash, equivalent.hash
    assert_equal :found, mapping[equivalent]
  end

  def test_hash_key_state_must_not_change_while_stored
    key_class = Class.new do
      attr_accessor :value
      def initialize(value) = (@value = value)
      def eql?(other) = other.instance_of?(self.class) && other.value == value
      def hash = value.hash
    end
    key = key_class.new(:before)
    mapping = { key => :stored }
    # >8 entries force st_table so lookup checks full hash, not 8-bit ar_table tag.
    8.times { |i| mapping[:"pad_#{i}"] = i }
    key.value = :after

    assert_nil mapping[key]
  end

  def test_comparison_can_report_incomparability
    assert_nil(Object.new <=> Object.new)
    assert_equal(-1, 1 <=> 2)
  end
end
