require 'rails_helper'

RSpec.describe "/carts", type: :request do
  let(:product) { create(:product) }
  let(:valid_attributes) {
    {
      product_id: product.id,
      quantity: 1
    }
  }

  let(:invalid_attributes) {
    {
      product_id: nil,
      quantity: 1
    }
  }
  let(:non_existent_attributes) {
    {
      product_id: 999999,
      quantity: 1
    }
  }

  let(:valid_headers) {
    {}
  }

  def setup_session_with_cart(cart = nil)
    cart ||= create(:cart)
    cart
  end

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
  
  describe "GET /show" do
    it "renders a successful response" do
      cart = setup_session_with_cart
      allow_any_instance_of(CartsController).to receive(:session).and_return({ cart_id: cart.id })
      get '/cart', as: :json
      expect(response).to be_successful
    end
  end

  describe "POST /create" do
    context "with valid parameters" do
      it "adds item to cart" do
        cart = setup_session_with_cart
        allow_any_instance_of(CartsController).to receive(:session).and_return({ cart_id: cart.id })
        
        expect {
          post '/cart', params: valid_attributes, headers: valid_headers, as: :json
        }.to change { cart.cart_items.count }.by(1)
      end

      it "renders a JSON response with the cart" do
        cart = setup_session_with_cart
        allow_any_instance_of(CartsController).to receive(:session).and_return({ cart_id: cart.id })
        post '/cart', params: valid_attributes, headers: valid_headers, as: :json
        
        expect(response).to have_http_status(:ok)
        expect(response.content_type).to match(a_string_including("application/json"))
      end
    end

    context "with nil product_id" do
      it "returns not found error" do
        cart = setup_session_with_cart
        allow_any_instance_of(CartsController).to receive(:session).and_return({ cart_id: cart.id })
        post '/cart', params: invalid_attributes, headers: valid_headers, as: :json
        
        expect(response).to have_http_status(:not_found)
        expect(response.content_type).to match(a_string_including("application/json"))
        expect(JSON.parse(response.body)['error']).to eq("Produto não encontrado")
      end
    end

    context "with non-existent product_id" do
      it "returns not found error" do
        cart = setup_session_with_cart
        allow_any_instance_of(CartsController).to receive(:session).and_return({ cart_id: cart.id })
        post '/cart', params: non_existent_attributes, headers: valid_headers, as: :json
        
        expect(response).to have_http_status(:not_found)
        expect(response.content_type).to match(a_string_including("application/json"))
        expect(JSON.parse(response.body)['error']).to eq("Produto não encontrado")
      end
    end

    context "with invalid quantity" do
      it "returns unprocessable entity error" do
        setup_session_with_cart
        post '/cart', params: { product_id: product.id, quantity: -1 }, headers: valid_headers, as: :json
        
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.content_type).to match(a_string_including("application/json"))
      end
    end

    context "when no cart exists in session" do
      it "creates a new cart and adds item" do
        allow_any_instance_of(CartsController).to receive(:session).and_return({})
        
        expect {
          post '/cart', params: valid_attributes, headers: valid_headers, as: :json
        }.to change(Cart, :count).by(1)
      end
    end
  end

  describe "DELETE /cart/:product_id" do
    let(:cart) { setup_session_with_cart }
    let(:product) { create(:product) }
    let!(:cart_item) { create(:cart_item, cart: cart, product: product) }

    before do
      allow_any_instance_of(CartsController).to receive(:session).and_return({ cart_id: cart.id })
    end

    it "removes the item from cart" do
      expect {
        delete "/cart/#{product.id}", as: :json
      }.to change { cart.cart_items.count }.by(-1)
      
      expect(response).to have_http_status(:ok)
    end

    it "returns error when product not in cart" do
      other_product = create(:product)
      delete "/cart/#{other_product.id}", as: :json
      
      expect(response).to have_http_status(:not_found)
      expect(JSON.parse(response.body)['error']).to eq("Produto não encontrado no carrinho")
    end
  end
end