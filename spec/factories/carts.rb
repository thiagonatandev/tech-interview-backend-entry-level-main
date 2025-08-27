# frozen_string_literal: true

FactoryBot.define do
  factory :cart do
    id { Faker::Number.unique.number(digits: 5) }
    total_price { 0 }
    last_interaction_at { Time.current }

    trait :abandoned do
      abandoned { true }
    end
  end
end
