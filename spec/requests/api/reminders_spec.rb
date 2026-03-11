require 'rails_helper'

RSpec.describe "Api::Reminders", type: :request do
  let(:user) { User.create!(email: "test@example.com", password: "password123", role: "caregiver") }
  let(:elder) { Elder.create!(name: "John Doe", birth_date: "1940-01-01", user: user) }
  let(:medication) { Medication.create!(name: "Aspirin", dosage: "100mg", frequency: "daily", elder: elder) }
  let(:reminder) { Reminder.create!(title: "Morning pill", message: "Take Aspirin", scheduled_at: 1.day.from_now, medication: medication) }
  let(:token) { JWT.encode({ user_id: user.id, exp: 24.hours.from_now.to_i }, "dev_secret_key", "HS256") }
  let(:headers) { { "Authorization" => "Bearer #{token}" } }

  describe "GET /api/reminders" do
    it "returns all reminders" do
      reminder
      get "/api/reminders", headers: headers
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.size).to eq(1)
    end

    it "filters by medication_id" do
      reminder
      get "/api/reminders?medication_id=#{medication.id}", headers: headers
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.size).to eq(1)
    end
  end

  describe "GET /api/reminders/:id" do
    it "returns a reminder" do
      get "/api/reminders/#{reminder.id}", headers: headers
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["title"]).to eq("Morning pill")
    end

    it "returns not found for invalid id" do
      get "/api/reminders/99999", headers: headers
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /api/reminders" do
    it "creates a reminder" do
      expect {
        post "/api/reminders", 
             params: { reminder: { title: "Evening pill", message: "Take vitamin", scheduled_at: 2.days.from_now, medication_id: medication.id } },
             headers: headers,
             as: :json
      }.to change(Reminder, :count).by(1)
      expect(response).to have_http_status(:created)
    end

    it "returns error for invalid data" do
      post "/api/reminders",
           params: { reminder: { title: "" } },
           headers: headers,
           as: :json
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PUT /api/reminders/:id" do
    it "updates a reminder" do
      put "/api/reminders/#{reminder.id}",
          params: { reminder: { title: "Updated reminder" } },
          headers: headers,
          as: :json
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["title"]).to eq("Updated reminder")
    end
  end

  describe "DELETE /api/reminders/:id" do
    it "deletes a reminder" do
      delete "/api/reminders/#{reminder.id}", headers: headers
      expect(response).to have_http_status(:no_content)
      expect(Reminder.exists?(reminder.id)).to be false
    end
  end

  describe "authentication" do
    it "returns unauthorized without token" do
      get "/api/reminders"
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
