class CreateQuotationDays < ActiveRecord::Migration[8.1]
  def change
    create_table :quotation_days do |t|
      t.references :agency, null: false, foreign_key: true
      t.references :quotation, null: false, foreign_key: true
      t.integer :day_number, null: false
      t.string :title, null: false
      t.text :description
      t.date :date
      t.integer :position

      t.timestamps
    end

    add_index :quotation_days, [ :quotation_id, :day_number ], unique: true
    add_index :quotation_days, :position
  end
end
