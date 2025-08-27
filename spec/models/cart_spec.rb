# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Cart, type: :model do
  context 'when validating' do
    it 'is invalid if total_price is less than 0' do
      cart = build(:cart, total_price: -1)
      expect(cart.valid?).to be_falsey
      expect(cart.errors[:total_price]).to include('must be greater than or equal to 0')
    end
  end

  describe '#mark_as_abandoned' do
    let(:cart) { create(:cart) }

    it 'marks the shopping cart as abandoned if inactive for a certain time' do
      cart.update(last_interaction_at: 3.hours.ago)
      expect { cart.mark_as_abandoned }.to change { cart.abandoned? }.from(false).to(true)
    end
  end

  describe '#calculate_total_price' do
    let(:cart) { create(:cart) }
    let!(:product1) { create(:product, price: 50) }
    let!(:product2) { create(:product, price: 30) }
    let!(:item1) { create(:cart_item, cart: cart, product: product1, quantity: 2) }
    let!(:item2) { create(:cart_item, cart: cart, product: product2, quantity: 1) }

    it 'sums all cart items prices correctly including product association' do
      cart.calculate_total_price
      expect(cart.total_price).to eq(130)
    end
  end

  describe '#touch_interaction!' do
    let(:cart) { create(:cart) }

    it 'updates last_interaction_at to current time' do
      expect { cart.touch_interaction! }.to change { cart.last_interaction_at }.to be_within(1.second).of(Time.current)
    end
  end
end
