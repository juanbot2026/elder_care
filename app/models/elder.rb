class Elder < ApplicationRecord
  belongs_to :user
  has_many :caregivers
  has_many :medications
  has_many :appointments
  has_many :contacts
end
