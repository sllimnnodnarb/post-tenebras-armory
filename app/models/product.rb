class Product < ApplicationRecord
  has_many_attached :photos

  CATEGORIES = %w[rifle handgun suppressor accessories ammunition clothing hats swag].freeze
  STATUSES = %w[active sold inactive].freeze

  validates :status, inclusion: { in: STATUSES }, allow_nil: true
  validates :name, :price, :category, presence: true
  validates :category, inclusion: { in: CATEGORIES }
end