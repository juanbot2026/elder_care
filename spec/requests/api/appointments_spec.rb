require 'rails_helper'

RSpec.describe "Api::Appointments", type: :request do
  let(:user) { User.create!(email: "test2@example.com", password: "password123", role: "caregiver") }
  let(:elder) { Elder.create!(name: "John Doe", birth_date: "1940-01-01", user: user) }
  let(:appointment) { Appointment.create!(title: "Doctor Visit", date: Date.tomorrow, elder: elder) }
  let(:token) { JWT.encode({ user_id: user.id, exp: 24.hours.from_now.to_i }, "dev_secret_key", "HS256") }
  let(:headers) { { "Authorization" => "Bearer #{token}" } }

  describe "GET /api/appointments" do
    it "returns all appointments" do
      appointment
      get "/api/appointments", headers: headers
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.size).to eq(1)
    end

    it "filters by elder_id" do
      appointment
      get "/api/appointments?elder_id=#{elder.id}", headers: headers
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.size).to eq(1)
    end
  end

  describe "GET /api/appointments/:id" do
    it "returns an appointment" do
      get "/api/appointments/#{appointment.id}", headers: headers
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["title"]).to eq("Doctor Visit")
    end

    it "returns not found for invalid id" do
      get "/api/appointments/99999", headers: headers
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /api/appointments" do
    it "creates an appointment" do
      expect {
        post "/api/appointments",
             params: { appointment: { title: "Checkup", date: Date.today, elder_id: elder.id } },
             headers: headers,
             as: :json
      }.to change(Appointment, :count).by(1)
      expect(response).to have_http_status(:created)
    end

    it "returns error for invalid data" do
      post "/api/appointments",
           params: { appointment: { title: "" } },
           headers: headers,
           as: :json
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PUT /api/appointments/:id" do
    it "updates an appointment" do
      put "/api/appointments/#{appointment.id}",
          params: { appointment: { title: "Updated Visit" } },
          headers: headers,
          as: :json
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["title"]).to eq("Updated Visit")
    end
  end

  describe "DELETE /api/appointments/:id" do
    it "deletes an appointment" do
      expect {
        delete "/api/appointments/#{appointment.id}", headers: headers
      }.to change(Appointment, :count).by(-1)
      expect(response).to have_http_status(:no_content)
    end
  end

  describe "authentication" do
    it "returns unauthorized without token" do
      get "/api/appointments"
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
