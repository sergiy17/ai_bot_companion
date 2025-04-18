class Companion < ApplicationRecord
  belongs_to :user
  has_many :messages, dependent: :destroy
  validates :personality_traits, presence: true
end