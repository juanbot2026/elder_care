class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  enum :role, { elder: 0, caregiver: 1, family_admin: 2 }, prefix: :role

  has_one :elder
  has_many :caregivers
  has_many :elders, through: :caregivers
end
