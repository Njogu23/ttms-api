class QuotationDayBlueprint < BaseBlueprint
  fields :id, :day_number, :title, :description, :position

  field :date do |day|
    day.date&.strftime("%Y-%m-%d")
  end

  view :with_items do
    include_view :default

    association :quotation_items, blueprint: QuotationItemBlueprint
  end
end
