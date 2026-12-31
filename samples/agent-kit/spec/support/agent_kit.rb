# Helpers and guards for the rules in AGENTS.md. Load this after webmock, or stubbed calls are not seen.

require "net/http"

# Fails a spec when code reaches the network or sends mail while a database transaction is open.
# The transaction that wraps each spec does not count.
module NoIoInTransaction
  class Error < StandardError; end

  def self.check!(what)
    return if ActiveRecord.all_open_transactions.empty?

    raise Error, "#{what} happened inside a transaction. Claim inside it, call after it, then record the result."
  end

  module Http
    def request(req, ...)
      NoIoInTransaction.check!("HTTP #{req.method} #{address}#{req.path}")
      super
    end
  end

  def self.delivering_email(mail) = check!("Mail to #{mail.to&.size.to_i} address(es)")
end

Net::HTTP.prepend(NoIoInTransaction::Http)
ActionMailer::Base.register_interceptor(NoIoInTransaction) if defined?(ActionMailer)

module AgentKitHelpers
  # The SQL a block runs. Compare two sizes to prove there is no N+1:
  #   expect(queries_during { list(20) }.size).to eq(queries_during { list(2) }.size)
  def queries_during(&block)
    seen = []
    counter = lambda do |event|
      seen << event.payload[:sql] unless event.payload[:cached] || %w[SCHEMA TRANSACTION].include?(event.payload[:name])
    end
    ActiveSupport::Notifications.subscribed(counter, "sql.active_record", &block)
    seen
  end

  # Runs the block in real threads and returns every result. Needs real commits, so give the group
  # `self.use_transactional_tests = false` and delete its rows afterwards.
  def in_threads(count)
    threads = Array.new(count) do |index|
      Thread.new { ActiveRecord::Base.connection_pool.with_connection { yield index } }
    end
    threads.map(&:value)
  end
end

RSpec.configure { |config| config.include AgentKitHelpers }
