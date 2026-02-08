require 'rails_helper'

RSpec.describe Agency, type: :model do
  describe 'validations' do
    subject { build(:agency) }

    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:subdomain) }
    it { should validate_uniqueness_of(:subdomain).case_insensitive }
    it { should validate_inclusion_of(:status).in_array(%w[trial active past_due cancelled]) }
  end

  describe 'associations' do
    it { should have_many(:users).dependent(:destroy) }
  end

  describe 'subdomain normalization' do
    it 'converts subdomain to lowercase' do
      agency = create(:agency, subdomain: 'ACME-Travels')
      expect(agency.subdomain).to eq('acme-travels')
    end

    it 'rejects invalid subdomains' do
      agency = build(:agency, subdomain: 'invalid_subdomain')
      expect(agency).not_to be_valid
      expect(agency.errors[:subdomain]).to be_present
    end
  end

  describe '#active?' do
    it 'returns true for trial status' do
      agency = build(:agency, status: 'trial')
      expect(agency.active?).to be true
    end

    it 'returns true for active status' do
      agency = build(:agency, status: 'active')
      expect(agency.active?).to be true
    end

    it 'returns false for cancelled status' do
      agency = build(:agency, status: 'cancelled')
      expect(agency.active?).to be false
    end
  end

  describe 'trial period' do
    it 'sets trial end date after creation' do
      agency = create(:agency)
      expect(agency.trial_ends_at).to be_present
      expect(agency.trial_ends_at).to be > Date.current
    end

    it 'calculates days remaining in trial' do
      agency = create(:agency)
      expect(agency.days_remaining_in_trial).to be > 0
    end
  end
end
