# frozen_string_literal: true

FactoryBot.define do
  factory :cart_item do
    id { Faker::Number.unique.number(digits: 5) }
    association :cart
    association :product
    quantity { 1 }
  end
end
