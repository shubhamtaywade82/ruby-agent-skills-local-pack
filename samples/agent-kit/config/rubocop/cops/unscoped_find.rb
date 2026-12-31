module RuboCop
  module Cop
    module Kit
      # Loading by an id from the request, without the owner, lets one user read another user's records.
      # List models that everyone may see in PublicModels.
      #
      #   # bad
      #   Order.find(params[:id])
      #
      #   # good
      #   current_user.orders.find(params.expect(:id))
      class UnscopedFind < Base
        MSG = "Load `%<model>s` through its owner, or add it to PublicModels in config/rubocop/kit.yml if everyone may see it.".freeze
        FINDERS = %i[find find_by find_by! where exists?].freeze

        def on_send(node)
          return unless FINDERS.include?(node.method_name) && node.receiver&.const_type?
          return if cop_config.fetch("PublicModels", []).include?(node.receiver.const_name)
          return unless node.arguments.any? { |argument| argument.source.match?(/\bparams\b/) }

          add_offense(node, message: format(MSG, model: node.receiver.const_name))
        end
      end
    end
  end
end
