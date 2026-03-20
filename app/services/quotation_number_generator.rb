class QuotationNumberGenerator
  PREFIX = "QUO"

  def initialize(agency)
    @agency = agency
  end

  def generate
    prefix = "#{PREFIX}-#{Date.current.strftime('%Y%m')}"

    Quotation.unscoped.transaction do
      last = Quotation.unscoped
                      .where(agency: @agency)
                      .where("quotation_number LIKE ?", "#{prefix}-%")
                      .order(quotation_number: :desc)
                      .lock
                      .first

      seq = last ? last.quotation_number.split("-").last.to_i + 1 : 1
      "#{prefix}-#{seq.to_s.rjust(3, '0')}"
    end
  end
end
