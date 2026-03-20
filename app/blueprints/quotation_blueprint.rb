class QuotationBlueprint < BaseBlueprint
  fields :id, :quotation_number, :title, :client_name, :client_email, :client_phone,
         :group_size, :number_of_rooms, :status, :currency, :markup_type,
         :default_markup_percentage, :total_cost_cents, :total_price_cents,
         :profit_cents, :notes

  field :travel_start_date do |q|
    q.travel_start_date&.strftime("%Y-%m-%d")
  end

  field :travel_end_date do |q|
    q.travel_end_date&.strftime("%Y-%m-%d")
  end

  field :valid_until do |q|
    q.valid_until&.strftime("%Y-%m-%d")
  end

  field :total_cost do |q|
    q.total_cost_cents / 100.0
  end

  field :total_price do |q|
    q.total_price_cents / 100.0
  end

  field :profit do |q|
    q.profit_cents / 100.0
  end

  field :created_at do |q|
    q.created_at.strftime("%Y-%m-%d")
  end

  view :detailed do
    include_view :default

    association :quotation_days, blueprint: QuotationDayBlueprint, view: :with_items
  end
end
