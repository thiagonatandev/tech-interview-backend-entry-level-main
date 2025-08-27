class Cart < ApplicationRecord
  validates_numericality_of :total_price, greater_than_or_equal_to: 0

  has_many :cart_items, dependent: :destroy
  has_many :products, through: :cart_items

  def calculate_total_price
    self.total_price = cart_items.includes(:product).sum { |item| item.total_price }
  end

  def mark_as_abandoned
    update(abandoned: true)
  end

  def touch_interaction!
    update(last_interaction_at: Time.current)
  end
end
