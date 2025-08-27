# frozen_string_literal: true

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

  after_commit :touch_cart_interaction
  after_commit :update_cart_total

  private

  def touch_cart_interaction
    cart.touch_interaction!
  end

  def update_cart_total
    cart.update_cart_total
  end
end
