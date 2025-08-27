# frozen_string_literal: true

class Cart < ApplicationRecord
  validates_numericality_of :total_price, greater_than_or_equal_to: 0

  has_many :cart_items, dependent: :destroy
  has_many :products, through: :cart_items

  def calculate_total_price
    cart_items.joins(:product).sum('cart_items.quantity * products.price')
  end

  def update_cart_total
    new_total = calculate_total_price
    update(total_price: new_total) if total_price != new_total
  end

  def mark_as_abandoned
    update(abandoned: true)
  end

  def touch_interaction!
    update(last_interaction_at: Time.current)
    if abandoned
      update(abandoned: false)
    end
  end
end
