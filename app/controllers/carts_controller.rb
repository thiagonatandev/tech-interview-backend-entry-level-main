# frozen_string_literal: true

class CartsController < ApplicationController
  before_action :set_cart

  # POST /cart
  def create
    add_or_update_item
  end

  # GET /cart
  def show
    render json: serialize_cart
  end

  # POST /cart/add_item
  def add_item
    add_or_update_item
  end

  # DELETE /cart/:product_id
  def remove_item
    item = @cart.cart_items.find_by(product_id: params[:product_id])
    if item
      item.destroy
      render json: serialize_cart
    else
      render json: { error: 'Produto não encontrado no carrinho' }, status: :not_found
    end
  end

  private

  def add_or_update_item
    product = Product.find_by(id: params[:product_id])
    unless product
      render json: { error: 'Produto não encontrado' }, status: :not_found
      return
    end

    item = @cart.cart_items.find_or_initialize_by(product: product)
    item.quantity = params[:quantity].to_i

    if item.save
      render json: serialize_cart
    else
      render json: { error: item.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def set_cart
    @cart = Cart.find_by(id: session[:cart_id])
    return if @cart

    @cart = Cart.create!
    session[:cart_id] = @cart.id
  end

  def serialize_cart
    {
      id: @cart.id,
      products: @cart.cart_items.includes(:product).map do |item|
        {
          id: item.product.id,
          name: item.product.name,
          quantity: item.quantity,
          unit_price: item.unit_price.to_f,
          total_price: item.total_price.to_f
        }
      end,
      total_price: @cart.total_price.to_f
    }
  end
end
