module RuboCop
  module Cop
    module Kit
      # A skipped spec proves nothing, and a focused one hides all the others.
      #
      #   # bad
      #   xit "refunds the buyer" do
      #
      #   # good: fix the cause, or delete the spec and say why in the pull request
      class SkippedSpec < Base
        MSG = "`%<name>s` keeps specs from running. Fix the cause, or delete the spec and say why.".freeze
        METHODS = %i[skip pending xit xspecify xexample xdescribe xcontext fit fspecify fexample fdescribe fcontext].freeze
        METADATA = %i[skip pending focus].freeze

        def on_send(node)
          return unless node.receiver.nil?

          marked = METHODS.include?(node.method_name) ? node.method_name : metadata(node)
          add_offense(node, message: format(MSG, name: marked)) if marked
        end

        private

        def metadata(node)
          names = node.arguments.select(&:sym_type?).map(&:value)
          names += node.last_argument.keys.select(&:sym_type?).map(&:value) if node.last_argument&.hash_type?
          (names & METADATA).first if %i[it specify example describe context].include?(node.method_name)
        end
      end
    end
  end
end
