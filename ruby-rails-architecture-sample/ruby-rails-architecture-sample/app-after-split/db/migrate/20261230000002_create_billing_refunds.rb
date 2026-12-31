class CreateBillingRefunds < ActiveRecord::Migration[8.1]
  def change
    create_table :billing_refunds do |t|
      t.references :account, null: false, foreign_key: true, index: false
      t.string  :key,          null: false
      t.string  :payment_id,   null: false
      t.bigint  :amount_cents, null: false
      t.string  :status,       null: false, default: "requested"
      t.string  :provider_refund_id
      # Who closed a refund that was paid another way, why, and on what proof.
      t.string   :closed_by
      t.text     :closed_reason
      t.text     :closed_evidence
      t.datetime :closed_at
      t.timestamps

      t.index %i[account_id key], unique: true
      t.index %i[account_id status updated_at]
      t.check_constraint "amount_cents > 0", name: "billing_refunds_amount"
      t.check_constraint "status IN ('requested', 'sending', 'succeeded', 'failed', 'paid_by_hand')",
                         name: "billing_refunds_status"
      t.check_constraint "(status = 'succeeded') = (provider_refund_id IS NOT NULL)",
                         name: "billing_refunds_receipt"
      t.check_constraint "status <> 'paid_by_hand' OR num_nonnulls(closed_by, closed_reason, closed_evidence, closed_at) = 4",
                         name: "billing_refunds_closure"
    end
  end
end
