class Caregiver < ApplicationRecord
  belongs_to :user
  belongs_to :elder
end
