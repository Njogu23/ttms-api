class FixQuotationNumberUniqueIndex < ActiveRecord::Migration[8.1]
  def change
    remove_index :quotations, :quotation_number
    add_index :quotations, [ :agency_id, :quotation_number ], unique: true
  end
end
