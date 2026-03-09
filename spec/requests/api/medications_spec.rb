require 'rails_helper'

RSpec.describe "Api::Medications", type: :request do
  let(:user) { User.create!(email: "test@example.com", password: "password123", role: "caregiver") }
  let(:elder) { Elder.create!(name: "John Doe", birth_date: "1940-01-01", user: user) }
  let(:medication) { Medication.create!(name: "Aspirin", dosage: "100mg", frequency: "daily", elder: elder) }
  let(:token) { JWT.encode({ user_id: user.id, exp: 24.hours.from_now.to_i }, "dev_secret_key", "HS256") }
  let(:headers) { { "Authorization" => "Bearer #{token}" } }

  describe "GET /api/medications" do
    it "returns all medications" do
      medication
      get "/api/medications", headers: headers
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.size).to eq(1)
    end

    it "filters by elder_id" do
      medication
      get "/api/medications?elder_id=#{elder.id}", headers: headers
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.size).to eq(1)
    end
  end

  describe "GET /api/medications/:id" do
    it "returns a medication" do
      get "/api/medications/#{medication.id}", headers: headers
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["name"]).to eq("Aspirin")
    end

    it "returns not found for invalid id" do
      get "/api/medications/99999", headers: headers
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /api/medications" do
    it "creates a medication" do
      expect {
        post "/api/medications", 
             params: { medication: { name: "Ibuprofen", dosage: "200mg", frequency: "twice daily", elder_id: elder.id } },
             headers: headers,
             as: :json
      }.to change(Medication, :count).by(1)
      expect(response).to have_http_status(:created)
    end

    it "returns error for invalid data" do
      post "/api/medications",
           params: { medication: { name: "" } },
           headers: headers,
           as: :json
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PUT /api/medications/:id" do
    it "updates a medication" do
      put "/api/medications/#{medication.id}",
          params: { medication: { name: "Aspirin Updated" } },
          headers: headers,
          as: :json
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["name"]).to eq("Aspirin Updated")
    end
  end

  describe "DELETE /api/medications/:id" do
    it "deletes a medication" do
      expect {
        delete "/api/medications/#{medication.id}", headers: headers
      }.to change(Medication, :count).by(-1)
      expect(response).to have_http_status(:no_content)
    end
  end

  describe "authentication" do
    it "returns unauthorized without token" do
      get "/api/medications"
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
