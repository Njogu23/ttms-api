require 'rails_helper'

RSpec.describe 'Api::V1::Health', type: :request do
  describe 'GET /api/v1/health' do
    it 'returns health status' do
      get '/api/v1/health'

      expect(response).to have_http_status(:ok)

      json = JSON.parse(response.body)
      expect(json['status']).to eq('ok')
      expect(json['version']).to eq('v1')
      expect(json['database']).to eq('connected')
      expect(json['redis']).to eq('connected')
    end
  end
end
