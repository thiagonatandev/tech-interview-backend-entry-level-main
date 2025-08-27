FactoryBot.define do
  factory :product do
    name { "Product #{SecureRandom.hex(2)}" }
    price { 100.0 }
  end
end