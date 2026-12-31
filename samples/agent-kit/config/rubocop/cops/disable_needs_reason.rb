module RuboCop
  module Cop
    module Kit
      # Switching a check off is allowed when the reason stands beside it.
      #
      #   # bad
      #   # rubocop:disable Rails/OutputSafety
      #
      #   # good
      #   # rubocop:disable Rails/OutputSafety -- the text comes from our own locale file
      class DisableNeedsReason < Base
        MSG = "Say why this check is off: `# rubocop:disable Some/Cop -- the reason`.".freeze

        def on_new_investigation
          processed_source.comments.each do |comment|
            add_offense(comment) if comment.text.match?(/rubocop:(disable|todo)\b/) && !comment.text.match?(/ -- \S/)
          end
        end
      end
    end
  end
end
