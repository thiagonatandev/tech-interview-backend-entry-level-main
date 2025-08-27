# frozen_string_literal: true

FactoryBot.define do
  factory :product do
    id { Faker::Number.unique.number(digits: 5) }
    name { "Product #{SecureRandom.hex(2)}" }
    price { 100.0 }
  end
end
