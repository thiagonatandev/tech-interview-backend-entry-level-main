FactoryBot.define do
  factory :cart do
    total_price { 0 }
    last_interaction_at { Time.current }
    
    trait :abandoned do
      abandoned { true }
    end
  end
end