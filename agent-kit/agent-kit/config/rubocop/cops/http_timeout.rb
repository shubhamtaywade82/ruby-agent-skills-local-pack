module RuboCop
  module Cop
    module Kit
      # Net::HTTP waits 60 seconds by default, so one slow service can hold every thread.
      #
      #   # bad
      #   Net::HTTP.get(uri)
      #
      #   # good
      #   Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 2, read_timeout: 5) { |http| http.get(uri) }
      class HttpTimeout < Base
        MSG = "Set `open_timeout` and `read_timeout`: the default is 60 seconds.".freeze
        TIMEOUTS = %w[open_timeout read_timeout].freeze
        SHORTCUTS = %i[get get_response post post_form].freeze

        def on_send(node)
          return unless node.receiver&.const_type? && node.receiver.const_name == "Net::HTTP"

          limited = case node.method_name
          when *SHORTCUTS then false
          when :start then sets_timeouts?(node.source) || (node.source.include?("**") && file_sets_timeouts?)
          when :new then file_sets_timeouts?
          else true
          end
          add_offense(node) unless limited
        end

        private

        # The timeouts may stand in a constant or on the next lines.
        def file_sets_timeouts? = sets_timeouts?(processed_source.buffer.source)

        def sets_timeouts?(source) = TIMEOUTS.all? { |name| source.include?(name) }
      end
    end
  end
end
