class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable
  has_one :companion, dependent: :destroy
  has_many :messages, through: :companion
end