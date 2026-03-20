class CreateServices < ActiveRecord::Migration[8.1]
  def change
    create_table :services do |t|
      t.references :agency, null: false, foreign_key: true
      t.references :supplier, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description
      t.string :service_type
      t.string :unit_type, null: false
      t.boolean :active, default: true, null: false

      t.timestamps
    end

    add_index :services, :unit_type
    add_index :services, :active
  end
end
