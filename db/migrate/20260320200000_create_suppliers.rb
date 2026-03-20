class CreateSuppliers < ActiveRecord::Migration[8.1]
  def change
    create_table :suppliers do |t|
      t.references :agency, null: false, foreign_key: true
      t.string :name, null: false
      t.string :supplier_type, null: false
      t.string :contact_email
      t.string :contact_phone
      t.string :location
      t.text :notes
      t.boolean :active, default: true, null: false

      t.timestamps
    end

    add_index :suppliers, :supplier_type
    add_index :suppliers, :active
  end
end
