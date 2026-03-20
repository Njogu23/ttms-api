class QuotationCalculator
  def initialize(quotation)
    @quotation = quotation
  end

  def recalculate!
    total_cost  = sum_items(:total_cost_cents)
    total_price = sum_items(:total_price_cents)

    @quotation.update_columns(
      total_cost_cents:  total_cost,
      total_price_cents: total_price,
      profit_cents:      total_price - total_cost
    )
  end

  private

  # Uses a join query to bypass MultiTenant default scopes so this can be
  # called safely from callbacks and background jobs regardless of Current state.
  def sum_items(column)
    QuotationItem.unscoped
                 .joins(:quotation_day)
                 .where(quotation_days: { quotation_id: @quotation.id })
                 .sum(column)
  end
end
