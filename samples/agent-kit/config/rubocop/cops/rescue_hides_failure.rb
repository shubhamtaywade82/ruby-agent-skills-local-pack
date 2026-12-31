module RuboCop
  module Cop
    module Kit
      # A failed call is not an empty result.
      #
      #   # bad
      #   rescue Warehouse::Unavailable => e
      #     Rails.logger.error(e.message)
      #     0
      #
      #   # good: let it raise, or answer with something the caller can tell apart
      #   rescue Warehouse::Unavailable
      #     StockLevel.unknown
      #
      # Errors in AllowedErrors describe bad input, so `nil` or `false` is a real answer for them.
      class RescueHidesFailure < Base
        MSG = "This hides the failure: the caller sees `%<value>s` as a real answer. Let it raise, or return " \
              "something that says it failed.".freeze
        LOG_ONLY = "a log line and nothing else".freeze

        def on_resbody(node)
          return if node.body.nil? || only_input_errors?(node)

          value = empty_answer(node.body)
          add_offense(node.loc.keyword, message: format(MSG, value:)) if value
        end

        private

        def only_input_errors?(node)
          names = node.exceptions.map(&:const_name)
          names.any? && names.all? { |name| cop_config.fetch("AllowedErrors", []).include?(name) }
        end

        def empty_answer(body)
          statements = body.begin_type? ? body.children : [body]
          return LOG_ONLY if statements.all? { |statement| log_call?(statement) }

          last = statements.last
          last = last.children.first if last.return_type?
          return "nil" if last.nil?

          last.source if empty_literal?(last)
        end

        def log_call?(node) = node.send_type? && node.receiver&.source.to_s.match?(/\b(Rails\.)?logger\z/)

        def empty_literal?(node)
          node.nil_type? || node.false_type? || (node.array_type? && node.children.empty?) ||
            (node.hash_type? && node.children.empty?) || (node.numeric_type? && node.value.zero?)
        end
      end
    end
  end
end
