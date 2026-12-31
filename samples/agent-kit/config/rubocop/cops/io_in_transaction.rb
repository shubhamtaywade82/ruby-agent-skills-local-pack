module RuboCop
  module Cop
    module Kit
      # HTTP, mail and sleep hold the row locks and the connection, and a rollback cannot undo them.
      # This sees only calls written inside the block. spec/support/agent_kit.rb catches the rest while specs run.
      #
      #   # bad
      #   order.with_lock { PaymentGateway.refund(order) }
      #
      #   # good
      #   refund = order.with_lock { order.claim_refund! }
      #   PaymentGateway.refund(refund)
      class IoInTransaction < Base
        MSG = "Do not call `%<call>s` inside a transaction. Claim inside it, call after it, then record the result.".freeze
        TRANSACTION_METHODS = %i[transaction with_lock].freeze

        def on_send(node)
          return unless io_call?(node) && inside_transaction?(node)

          add_offense(node, message: format(MSG, call: [node.receiver&.source, node.method_name].compact.join(".")))
        end

        private

        def io_call?(node)
          return true if node.method?(:deliver_now) || (node.method?(:sleep) && node.receiver.nil?)

          node.receiver&.const_type? && node.receiver.const_name.match?(Regexp.new(cop_config.fetch("IoConstants")))
        end

        def inside_transaction?(node)
          node.each_ancestor(:any_block).any? { |block| TRANSACTION_METHODS.include?(block.method_name) }
        end
      end
    end
  end
end
