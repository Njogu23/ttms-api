require 'rails_helper'

RSpec.describe MultiTenant do
  let(:agency1) { create(:agency) }
  let(:agency2) { create(:agency) }
  let!(:user1) { create(:user, agency: agency1) }
  let!(:user2) { create(:user, agency: agency2) }


  before do
    Current.reset
  end

  after do
    Current.reset
  end

  describe 'default scope' do
    it 'filters records by current agency' do
      Current.agency = agency1
      expect(User.all).to contain_exactly(user1)

      Current.agency = agency2
      expect(User.all).to contain_exactly(user2)
    end

    it 'returns no records when no agency is set' do
      Current.agency = nil
      expect(User.all).to be_empty
    end
  end

  describe 'auto-assign agency on create' do
    it 'assigns current agency to new records' do
      Current.agency = agency1
      new_user = User.create!(
        email: 'new@example.com',
        password: 'password123',
        password_confirmation: 'password123',
        first_name: 'New',
        last_name: 'User',
        role: 'agent'
      )

      expect(new_user.agency).to eq(agency1)
    end
  end
end
