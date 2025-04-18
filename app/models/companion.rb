class Companion < ApplicationRecord
  belongs_to :user
  has_many :messages, dependent: :destroy
  validates :personality_traits, presence: true
  before_validation :strip_personality_traits

  private

  def strip_personality_traits
    self.personality_traits = personality_traits.strip if personality_traits.present?
  end
end