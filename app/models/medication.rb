class Medication < ApplicationRecord
  belongs_to :elder
  has_many :reminders
end
