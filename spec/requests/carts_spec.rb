require 'rails_helper'

RSpec.describe "/carts", type: :request do
  describe "POST /add_item" do
    let(:cart) { create(:cart) }
    let(:product) { create(:product) }

    before do
      allow_any_instance_of(CartsController).to receive(:session).and_return({ cart_id: cart.id })
      
      post '/cart/add_item', params: { product_id: product.id, quantity: 1 }, as: :json
    end

    context 'when the product already is in the cart' do
      it 'updates the quantity of the existing item in the cart' do
        expect {
          post '/cart/add_item', params: { product_id: product.id, quantity: 4 }, as: :json
        }.to change { cart.cart_items.find_by(product_id: product.id).quantity }.from(1).to(4)
      end
    end
  end
end