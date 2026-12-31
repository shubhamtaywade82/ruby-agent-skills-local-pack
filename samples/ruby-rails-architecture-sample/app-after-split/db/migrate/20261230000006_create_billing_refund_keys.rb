class CreateBillingRefundKeys < ActiveRecord::Migration[8.1]
  def up
    create_table :billing_refund_keys do |t|
      t.references :account, null: false, foreign_key: true, index: false
      t.string :key,     null: false
      t.string :backend, null: false
      t.timestamps

      t.index %i[account_id key], unique: true # one owner for each key
      t.check_constraint "backend IN ('local', 'remote')", name: "billing_refund_keys_backend"
    end

    execute <<~SQL
      ALTER TABLE billing_refund_keys ENABLE ROW LEVEL SECURITY;
      ALTER TABLE billing_refund_keys FORCE ROW LEVEL SECURITY;
      CREATE POLICY account_isolation ON billing_refund_keys
        USING (account_id = NULLIF(current_setting('app.account_id', true), '')::bigint);
    SQL
  end

  def down
    drop_table :billing_refund_keys
  end
end
