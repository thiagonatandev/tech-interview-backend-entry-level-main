class CartItem < ApplicationRecord
  belongs_to :cart
  belongs_to :product

  validates :quantity, numericality: { greater_than: 0 }

  def unit_price
    product.price
  end

  def total_price
    unit_price * quantity
  end

  after_create  :touch_cart_interaction
  after_update  :touch_cart_interaction
  after_destroy :touch_cart_interaction
  after_save :update_cart_total
  after_destroy :update_cart_total
  
  private

  def touch_cart_interaction
    cart.touch_interaction!
  end

  def update_cart_total
    cart.calculate_total_price
  end
end