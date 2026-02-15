# Handles individual payments for invoices
class Payment < ApplicationRecord
  PAYMENT_METHODS = { 
    cash: 1, 
    check: 2, 
    charge: 3 
  }.freeze
  
  # Old constant name kept for compatibility
  METHODS = PAYMENT_METHODS

  before_save :set_payment_method_id_from_raw

  belongs_to :invoice

  attr_accessor :raw_payment_method

  validates :payment_method_id, inclusion: { 
    in: PAYMENT_METHODS.values, 
    message: "must be a valid payment type" 
  }
  validates :payment_method_id, :amount, :invoice_id, presence: true
  validates :amount, numericality: { greater_than: 0, only_integer: true }

  # Returns the payment method name as a symbol (e.g. :cash)
  def payment_method_symbol
    PAYMENT_METHODS.key(payment_method_id)
  end
  
  # Keep old method name for existing code
  alias_method :payment_method, :payment_method_symbol
  
  # Returns amount in dollars for display
  def amount_in_dollars
    amount / 100.0
  end

  # Set the payment_method_id based on the provided raw symbol
  def set_payment_method_id_from_raw
    return unless raw_payment_method
    
    if valid_payment_method?
      self.payment_method_id = PAYMENT_METHODS[raw_payment_method]
    else
      errors.add(:raw_payment_method, "is not valid")
      throw(:abort)
    end
  end
  
  # Old alias for backward compatibility  
  alias_method :set_payment_method_id, :set_payment_method_id_from_raw

  # Check if the given method is valid
  def valid_payment_method?
    raw_payment_method.is_a?(Symbol) && PAYMENT_METHODS.key?(raw_payment_method)
  end
end


