class Message < ApplicationRecord
  belongs_to :companion
  validates :content, presence: true
end