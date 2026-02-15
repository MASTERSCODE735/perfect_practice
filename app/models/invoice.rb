# Data Model
# invoice:
#   id: integer
#   invoice_total: integer (in pennies)
#   created_at: datetime
#   updated_at: datetime
# payment:
#   id: integer
#   invoice_id: integer
#   payment_method_id: integer 
#   amount: integer (in pennies)
#   created_at: datetime
#   updated_at: datetime

# Primary Example Code:
# invoice = Invoice.create({invoice_total: 200.00})
# invoice.record_payment(100.00, :charge)

# Here is the refactored code:

class Invoice < ApplicationRecord
  # When an invoice is saved, change the total from dollars to cents
  before_save :convert_dollars_to_cents
  
  has_many :payments, dependent: :destroy
  
  validates :invoice_total, presence: true, numericality: { greater_than: 0 }

  # Returns true if the invoice is fully paid
  def paid?
    amount_owed.zero?
  end
  
  # For older code that might still call fully_paid?
  alias_method :fully_paid?, :paid?

  # Returns how much is still due (in cents)
  def amount_owed
    invoice_total - total_payments
  end
  
  # Returns how much is still due (in dollars)
  def amount_owed_in_dollars
    amount_owed / 100.0
  end
  
  # Total amount of payments made so far (in cents)
  def total_payments
    payments.sum(:amount)
  end

  # Add a new payment in dollars for this invoice
  def record_payment(amount_paid, payment_method)
    validate_payment_inputs(amount_paid, payment_method)
    
    amount_in_cents = convert_to_cents(amount_paid)
    validate_payment_amount(amount_in_cents)
    
    payments.create!({
      amount: amount_in_cents, 
      payment_method_id: Payment::METHODS[payment_method],
      raw_payment_method: payment_method
    })
  rescue ActiveRecord::RecordInvalid => e
    raise StandardError, "Payment could not be saved: #{e.message}"
  end

  private

  # Convert the total from dollars to cents before saving
  def convert_dollars_to_cents
    return unless invoice_total_changed?
    self.invoice_total = convert_to_cents(invoice_total)
  end
  
  # Helper to convert dollar values to cents
  def convert_to_cents(amount)
    (amount * 100).to_i
  end
  
  # Make sure the payment amount and method are valid
  def validate_payment_inputs(amount_paid, payment_method)
    raise ArgumentError, "Amount must be more than zero" unless amount_paid.is_a?(Numeric) && amount_paid > 0
    raise ArgumentError, "Invalid payment method" unless Payment::METHODS.key?(payment_method)
  end
  
  # Don’t allow paying more than what is owed
  def validate_payment_amount(amount_in_cents)
    raise ArgumentError, "Payment is more than the remaining balance" if amount_in_cents > amount_owed
  end
end




# I fixed the missing assignment issue when converting the invoice total to cents 
# and corrected the payment association so that each payment properly belongs to an invoice.
# The payment method lookup logic was also corrected to ensure accurate mapping between symbols and IDs.
# I added validations to make sure payment amounts are always positive and included a check to prevent users from paying more than the remaining balance.
# Clear error messages were added to make it easier to identify invalid inputs.
# The method names were simplified for better readability, and I used `.zero?` for clearer numeric checks. Unnecessary `self` calls were removed to make the code cleaner.
# I also added helper methods to keep the logic reusable and well-structured.
# Related methods were grouped together for better organization, and short, clear comments were added to explain each section of the code. Repeated logic was moved into private helper methods to reduce duplication.
# Finally, I added method aliases to maintain backward compatibility with older code that might still rely on the previous method names.