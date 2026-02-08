require 'rails_helper'

RSpec.describe User, type: :model do
  after do
    Current.reset
  end
  describe 'validations' do
    subject { build(:user) }

    it { should validate_presence_of(:first_name) }
    it { should validate_presence_of(:last_name) }
    it { should validate_presence_of(:email) }
    it { should validate_presence_of(:role) }
  end

  describe 'associations' do
    it { should belong_to(:agency) }
  end

  describe 'email uniqueness scoped to agency' do
    let(:agency1) { create(:agency) }
    let(:agency2) { create(:agency) }

    before do
      Current.reset
    end

    it 'allows same email across different agencies' do
      user1 = create(:user, email: 'same@example.com', agency: agency1)
      user2 = build(:user, email: 'same@example.com', agency: agency2)

      expect(user2).to be_valid
    end

    it 'prevents duplicate emails within same agency' do
      user1 = create(:user, email: 'same@example.com', agency: agency1)
      user2 = build(:user, email: 'same@example.com', agency: agency1)

      expect(user2).not_to be_valid
    end
  end

  describe '#full_name' do
    it 'returns first and last name combined' do
      user = build(:user, first_name: 'John', last_name: 'Doe')
      expect(user.full_name).to eq('John Doe')
    end
  end

  describe '#admin?' do
    it 'returns true for admin role' do
      user = build(:user, :admin)
      expect(user.admin?).to be true
    end

    it 'returns false for non-admin role' do
      user = build(:user, role: 'agent')
      expect(user.admin?).to be false
    end
  end
end
