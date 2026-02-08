class CreateAgencies < ActiveRecord::Migration[8.1]
  def change
    create_table :agencies do |t|
      t.string :name, null: false
      t.string :subdomain, null: false

      # Subscription Status
      t.string :status, null: false, default: 'trial'
      # Possible values: 'trial', 'active', 'past_due', 'cancelled'
      t.string :stripe_customer_id
      t.string :stripe_subscription_id
      t.date :trial_ends_at
      t.jsonb :settings, default: {}
      t.jsonb :branding, default: {}

      t.timestamps
    end
    add_index :agencies, :subdomain, unique: true
    add_index :agencies, :stripe_customer_id, unique: true
    add_index :agencies, :status
  end
end
