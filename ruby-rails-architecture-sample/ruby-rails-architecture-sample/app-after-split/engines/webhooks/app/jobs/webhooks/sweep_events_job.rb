module Webhooks
  # Run every minute. Without it an event whose job was lost waits for ever.
  class SweepEventsJob < ApplicationJob
    def perform
      Event.sweep.each { |id| ProcessEventJob.perform_later(id) }
    end
  end
end
