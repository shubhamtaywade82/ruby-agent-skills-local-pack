module Webhooks
  # A durable inbox. One row for each provider event, processed at least once.
  class Event < ApplicationRecord
    LEASE = 5.minutes # longer than a handler may run
    MAX_ATTEMPTS = 8

    scope :pending, -> { where(processed_at: nil, failed_at: nil) }

    # Pending, due, and nobody is working on it: never claimed, or the worker that
    # claimed it is gone.
    def self.available
      pending.where(retry_at: [ nil, ..Time.current ])
             .merge(where(claimed_at: nil).or(where(claimed_at: ...LEASE.ago)))
    end

    def self.receive!(provider:, external_id:, payload:)
      event = create_or_find_by!(provider:, external_id:) { |record| record.payload = payload }
      ProcessEventJob.perform_later(event.id) if event.pending?
      event
    end

    # One UPDATE, so one of any number of workers gets it. Returns a token or nil.
    def self.claim(id)
      token = SecureRandom.uuid
      won = available.where(id:, attempts: ...MAX_ATTEMPTS)
                     .update_all([ "claimed_at = ?, claim_token = ?, attempts = attempts + 1", Time.current, token ])
      token if won == 1
    end

    def self.succeed(id, token)
      where(id:, claim_token: token)
        .update_all(processed_at: Time.current, claimed_at: nil, claim_token: nil, last_error: nil)
    end

    # Waits 2, 4, 8 ... minutes, then gives up. Only the error's class is stored:
    # a message can carry personal data.
    def self.release(id, token, error)
      event = find_by(id:, claim_token: token)
      return unless event

      exhausted = event.attempts >= MAX_ATTEMPTS
      where(id:, claim_token: token)
        .update_all(claimed_at: nil, claim_token: nil, last_error: error.class.name,
                    retry_at: (2**event.attempts).minutes.from_now,
                    failed_at: (Time.current if exhausted))
    end

    # Ids that need a job: the first one was lost, or a retry is due.
    def self.sweep
      available.where(attempts: MAX_ATTEMPTS..).update_all(failed_at: Time.current) # died on the last try
      available.where(created_at: ...1.minute.ago).ids
    end

    # What to alert on.
    def self.health
      oldest = pending.minimum(:created_at)

      { pending: pending.count, failed: where.not(failed_at: nil).count,
        oldest_pending_seconds: oldest ? (Time.current - oldest).to_i : 0 }
    end

    def pending? = processed_at.nil? && failed_at.nil?
  end
end
