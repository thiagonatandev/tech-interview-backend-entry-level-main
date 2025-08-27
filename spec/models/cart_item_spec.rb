# frozen_string_literal: true

require 'rails_helper'

RSpec.describe CartItem, type: :model do
  let(:product) { create(:product, price: 50.0) }
  let(:cart) { create(:cart) }
  let(:cart_item) { build(:cart_item, cart: cart, product: product, quantity: 2) }

  context 'when validating' do
    it 'validates numericality of quantity' do
      cart_item.quantity = 0
      expect(cart_item.valid?).to be_falsey
      expect(cart_item.errors[:quantity]).to include('must be greater than 0')
    end

    it 'validates quantity is greater than 0' do
      cart_item.quantity = -1
      expect(cart_item.valid?).to be_falsey
      expect(cart_item.errors[:quantity]).to include('must be greater than 0')
    end

    it 'is valid with proper attributes' do
      expect(cart_item.valid?).to be_truthy
    end
  end

  describe '#unit_price' do
    it 'returns the product price' do
      expect(cart_item.unit_price).to eq(50.0)
    end

    it 'reflects changes to product price' do
      product.update(price: 75.0)
      expect(cart_item.unit_price).to eq(75.0)
    end
  end

  describe '#total_price' do
    it 'calculates total price correctly' do
      expect(cart_item.total_price).to eq(100.0)
    end

    it 'updates when quantity changes' do
      cart_item.quantity = 3
      expect(cart_item.total_price).to eq(150.0)
    end

    it 'updates when product price changes' do
      product.update(price: 25.0)
      expect(cart_item.total_price).to eq(50.0)
    end
  end

  context 'associations' do
    it 'belongs to a cart' do
      expect(cart_item.cart).to eq(cart)
    end

    it 'belongs to a product' do
      expect(cart_item.product).to eq(product)
    end
  end
end
