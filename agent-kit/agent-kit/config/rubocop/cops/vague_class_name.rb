module RuboCop
  module Cop
    module Kit
      # Name a class after its concept or its job, never after a layer or a pattern.
      #
      #   # bad
      #   class RefundService
      #
      #   # good
      #   class OrderRefund
      class VagueClassName < Base
        MSG = "`%<name>s` names a layer or a pattern. Name the concept or the operation, such as `OrderRefund`.".freeze

        def on_class(node) = check(node)
        def on_module(node) = check(node)

        private

        def check(node)
          name = node.identifier.short_name.to_s
          return unless name.match?(Regexp.new(cop_config.fetch("VagueEndings")))

          add_offense(node.identifier, message: format(MSG, name:))
        end
      end
    end
  end
end
