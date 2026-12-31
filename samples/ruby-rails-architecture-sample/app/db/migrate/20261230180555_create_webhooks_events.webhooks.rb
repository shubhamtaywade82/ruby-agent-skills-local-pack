# This migration comes from webhooks (originally 20261230000004)
class CreateWebhooksEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :webhooks_events do |t|
      t.string   :provider,    null: false
      t.string   :external_id, null: false
      t.jsonb    :payload,     null: false
      t.integer  :attempts,    null: false, default: 0
      t.datetime :claimed_at
      t.string   :claim_token
      t.datetime :retry_at
      t.datetime :processed_at
      t.datetime :failed_at
      t.string   :last_error
      t.timestamps

      t.index %i[provider external_id], unique: true
      t.index :created_at, where: "processed_at IS NULL AND failed_at IS NULL", name: "index_webhooks_events_pending"
    end
  end
end
