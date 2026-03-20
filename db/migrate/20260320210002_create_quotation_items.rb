class CreateQuotationItems < ActiveRecord::Migration[8.1]
  def change
    create_table :quotation_items do |t|
      t.references :agency, null: false, foreign_key: true
      t.references :quotation_day, null: false, foreign_key: true
      t.references :service, foreign_key: true
      t.references :rate, foreign_key: true
      t.string :name, null: false
      t.text :description
      t.string :unit_type
      t.integer :quantity, default: 1, null: false
      t.integer :unit_cost_cents, default: 0, null: false
      t.integer :unit_price_cents, default: 0, null: false
      t.integer :total_cost_cents, default: 0, null: false
      t.integer :total_price_cents, default: 0, null: false
      t.text :notes
      t.integer :position

      t.timestamps
    end

    add_index :quotation_items, :position
  end
end
