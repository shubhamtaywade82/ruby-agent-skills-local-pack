Rails.application.configure do
  config.x.refund_gateway =
    Rails.env.local? ? ENV.fetch("REFUND_GATEWAY", "Billing::FakeGateway") : ENV.fetch("REFUND_GATEWAY")
end

# Stop at boot, not at the first refund.
Rails.application.config.to_prepare do
  Billing.check_configuration!
end

# Modules announce what happened; this file decides who listens.
ActiveSupport::Notifications.subscribe("refund_finished.billing") do |event|
  Rails.logger.info(event.payload.map { |key, value| "#{key}=#{value}" }.prepend("event=refund_finished").join(" "))
end

ActiveSupport::Notifications.subscribe("refund_paid_twice.billing") do |event|
  Rails.logger.error("event=refund_paid_twice account_id=#{event.payload[:account_id]} key=#{event.payload[:key]}")
end
