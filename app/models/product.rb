class Product < ApplicationRecord
  belongs_to :category, optional: true

  scope :by_category, ->(category_id) { where(category_id: category_id) if category_id.present? }
  scope :by_name, ->(name) { where("name ILIKE ?", "%#{name}%") if name.present? }
  scope :by_price_range, ->(min_price, max_price) {
    if min_price.present? && max_price.present?
      where(price: min_price..max_price)
    elsif min_price.present?
      where("price >= ?", min_price)
    elsif max_price.present?
      where("price <= ?", max_price)
    end
  }
  
end
