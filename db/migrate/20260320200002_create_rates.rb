class CreateRates < ActiveRecord::Migration[8.1]
  def change
    create_table :rates do |t|
      t.references :agency, null: false, foreign_key: true
      t.references :service, null: false, foreign_key: true
      t.integer :amount_cents, null: false
      t.string :currency, default: "USD", null: false
      t.string :season_name
      t.date :valid_from
      t.date :valid_to
      t.integer :pax_tier_min
      t.integer :pax_tier_max
      t.boolean :resident, default: false, null: false

      t.timestamps
    end

    add_index :rates, :season_name
    add_index :rates, :resident
    add_index :rates, [ :valid_from, :valid_to ]
  end
end
