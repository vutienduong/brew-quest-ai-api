require 'rails_helper'

RSpec.describe "Api::V1::ChatMessages", type: :request do
  describe "GET /create" do
    it "returns http success" do
      get "/api/v1/chat_messages/create"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /index" do
    it "returns http success" do
      get "/api/v1/chat_messages/index"
      expect(response).to have_http_status(:success)
    end
  end

end
