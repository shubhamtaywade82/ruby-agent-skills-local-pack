module Webhooks
  class ProcessEventJob < ApplicationJob
    # The handler must still be safe to run twice: a worker can die after the
    # work and before the row is marked, and a lease can run out.
    def perform(event_id)
      token = Event.claim(event_id)
      return unless token

      begin
        Webhooks.handler_class.call(Event.find(event_id))
      rescue StandardError => e
        Event.release(event_id, token, e) # the sweeper retries it
        Rails.error.report(e, handled: true, context: { webhook_event_id: event_id })
      else
        Event.succeed(event_id, token)
      end
    end
  end
end
