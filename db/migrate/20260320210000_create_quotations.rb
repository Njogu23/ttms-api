class CreateQuotations < ActiveRecord::Migration[8.1]
  def change
    create_table :quotations do |t|
      t.references :agency, null: false, foreign_key: true
      t.string :quotation_number
      t.string :title, null: false
      t.string :client_name, null: false
      t.string :client_email
      t.string :client_phone
      t.integer :group_size
      t.integer :number_of_rooms
      t.date :travel_start_date
      t.date :travel_end_date
      t.string :status, default: "draft", null: false
      t.string :currency, default: "USD", null: false
      t.text :notes
      t.string :markup_type, default: "percentage", null: false
      t.decimal :default_markup_percentage, precision: 10, scale: 4, default: 0
      t.integer :total_cost_cents, default: 0
      t.integer :total_price_cents, default: 0
      t.integer :profit_cents, default: 0
      t.date :valid_until

      t.timestamps
    end

    add_index :quotations, :status
    add_index :quotations, :quotation_number, unique: true
    add_index :quotations, :travel_start_date
  end
end
