require 'rails_helper'

RSpec.describe "Api::Contacts", type: :request do
  let(:user) { User.create!(email: "test3@example.com", password: "password123", role: "caregiver") }
  let(:elder) { Elder.create!(name: "John Doe", birth_date: "1940-01-01", user: user) }
  let(:contact) { Contact.create!(name: "Jane Doe", relationship: "Daughter", phone: "1234567890", elder: elder) }
  let(:token) { JWT.encode({ user_id: user.id, exp: 24.hours.from_now.to_i }, "dev_secret_key", "HS256") }
  let(:headers) { { "Authorization" => "Bearer #{token}" } }

  describe "GET /api/contacts" do
    it "returns all contacts" do
      contact
      get "/api/contacts", headers: headers
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.size).to eq(1)
    end

    it "filters by elder_id" do
      contact
      get "/api/contacts?elder_id=#{elder.id}", headers: headers
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.size).to eq(1)
    end
  end

  describe "GET /api/contacts/:id" do
    it "returns a contact" do
      get "/api/contacts/#{contact.id}", headers: headers
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["name"]).to eq("Jane Doe")
    end

    it "returns not found for invalid id" do
      get "/api/contacts/99999", headers: headers
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /api/contacts" do
    it "creates a contact" do
      expect {
        post "/api/contacts",
             params: { contact: { name: "John Smith", relationship: "Son", phone: "0987654321", elder_id: elder.id } },
             headers: headers,
             as: :json
      }.to change(Contact, :count).by(1)
      expect(response).to have_http_status(:created)
    end

    it "returns error for invalid data" do
      post "/api/contacts",
           params: { contact: { name: "" } },
           headers: headers,
           as: :json
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PUT /api/contacts/:id" do
    it "updates a contact" do
      put "/api/contacts/#{contact.id}",
          params: { contact: { name: "Jane Smith" } },
          headers: headers,
          as: :json
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["name"]).to eq("Jane Smith")
    end
  end

  describe "DELETE /api/contacts/:id" do
    it "deletes a contact" do
      expect {
        delete "/api/contacts/#{contact.id}", headers: headers
      }.to change(Contact, :count).by(-1)
      expect(response).to have_http_status(:no_content)
    end
  end

  describe "authentication" do
    it "returns unauthorized without token" do
      get "/api/contacts"
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
