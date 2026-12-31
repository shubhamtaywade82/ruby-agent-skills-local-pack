module RuboCop
  module Cop
    module Kit
      # Model callbacks run on imports, console fixes and in every spec, so they must not send mail or start work.
      #
      #   # bad
      #   after_create :send_welcome
      #   def send_welcome = UserMailer.welcome(self).deliver_later
      #
      #   # good: the workflow that means "someone signed up" sends it
      class CallbackSideEffect < Base
        MSG = "This callback calls `%<call>s`. Do that in the workflow that means it, where the caller can see it.".freeze
        CALLBACK = /\A(before|after|around)_(create|update|save|destroy|commit|validation|create_commit|update_commit|save_commit|destroy_commit)\z/
        SIDE_EFFECTS = %i[deliver_later deliver_now perform_later perform_now].freeze

        def on_class(node)
          methods = node.each_descendant(:def).to_h { |method| [method.method_name, method] }

          node.each_descendant(:send).select { |call| call.receiver.nil? && call.method_name.match?(CALLBACK) }.each do |callback|
            code = callback.arguments.select(&:sym_type?).filter_map { |name| methods[name.value] }
            code << callback.block_node if callback.block_node
            effect = code.flat_map { |body| body.each_descendant(:send).to_a }.find { |call| SIDE_EFFECTS.include?(call.method_name) }
            add_offense(callback, message: format(MSG, call: effect.method_name)) if effect
          end
        end
      end
    end
  end
end
