# frozen_string_literal: true

require 'rails_helper'
require 'sidekiq/testing'

Sidekiq::Testing.fake!

RSpec.describe MarkCartAsAbandonedJob, type: :job do
  describe '#perform' do
    it 'calls both private methods' do
      job = described_class.new

      expect(job).to receive(:mark_abandoned_carts)
      expect(job).to receive(:remove_old_abandoned_carts)

      job.perform
    end

    it 'is enqueued' do
      expect do
        described_class.perform_async
      end.to change(described_class.jobs, :size).by(1)
    end
  end

  describe '#mark_abandoned_carts' do
    let!(:active_recent_cart) { create(:cart, abandoned: false, last_interaction_at: 1.hour.ago) }
    let!(:active_old_cart) { create(:cart, abandoned: false, last_interaction_at: 4.hours.ago) }
    let!(:already_abandoned_cart) { create(:cart, abandoned: true, last_interaction_at: 4.hours.ago) }

    it 'marks carts as abandoned if inactive for 3 hours' do
      job = described_class.new

      expect do
        job.send(:mark_abandoned_carts)
      end.to change { active_old_cart.reload.abandoned }.from(false).to(true)
    end

    it 'does not mark recent carts as abandoned' do
      job = described_class.new

      expect do
        job.send(:mark_abandoned_carts)
      end.not_to(change { active_recent_cart.reload.abandoned })
    end

    it 'does not change already abandoned carts' do
      job = described_class.new

      expect do
        job.send(:mark_abandoned_carts)
      end.not_to(change { already_abandoned_cart.reload.abandoned })
    end
  end

  describe '#remove_old_abandoned_carts' do
    let!(:recent_abandoned_cart) { create(:cart, abandoned: true, last_interaction_at: 1.day.ago) }
    let!(:old_abandoned_cart) { create(:cart, abandoned: true, last_interaction_at: 8.days.ago) }
    let!(:active_old_cart) { create(:cart, abandoned: false, last_interaction_at: 8.days.ago) }

    it 'removes carts abandoned for more than 7 days' do
      job = described_class.new

      expect do
        job.send(:remove_old_abandoned_carts)
      end.to change { Cart.count }.by(-1)

      expect(Cart.exists?(old_abandoned_cart.id)).to be_falsey
    end

    it 'does not remove recently abandoned carts' do
      job = described_class.new

      expect do
        job.send(:remove_old_abandoned_carts)
      end.not_to(change { recent_abandoned_cart.reload })
    end

    it 'does not remove active carts even if old' do
      job = described_class.new

      expect do
        job.send(:remove_old_abandoned_carts)
      end.not_to(change { active_old_cart.reload })
    end
  end

  describe 'integration test' do
    let!(:cart_to_abandon) { create(:cart, abandoned: false, last_interaction_at: 4.hours.ago) }
    let!(:cart_to_remove) { create(:cart, abandoned: true, last_interaction_at: 8.days.ago) }
    let!(:cart_to_keep) { create(:cart, abandoned: false, last_interaction_at: 1.hour.ago) }

    it 'performs the complete job workflow' do
      Sidekiq::Testing.inline! do
        described_class.perform_async
      end

      expect(cart_to_abandon.reload.abandoned).to be_truthy
      expect(Cart.exists?(cart_to_remove.id)).to be_falsey
      expect(cart_to_keep.reload.abandoned).to be_falsey
    end
  end
end
