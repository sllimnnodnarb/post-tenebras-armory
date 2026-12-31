class Product < ApplicationRecord
  MAX_PHOTO_BYTES = 10.megabytes
  ALLOWED_PHOTO_TYPES = %w[image/jpeg image/png image/webp image/gif].freeze

  has_many_attached :photos, dependent: :purge_later

  CATEGORIES = %w[rifle handgun suppressor accessories ammunition clothing hats swag].freeze
  STATUSES = %w[active sold inactive].freeze

  validates :status, inclusion: { in: STATUSES }, allow_nil: true
  validates :name, :price, :category, presence: true
  validates :category, inclusion: { in: CATEGORIES }
  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validate :acceptable_photos

  def cover_photo
    photos.first
  end

  private

  def acceptable_photos
    photos.each do |photo|
      unless photo.content_type.in?(ALLOWED_PHOTO_TYPES)
        errors.add(:photos, "must be a JPEG, PNG, WebP, or GIF")
      end

      if photo.byte_size > MAX_PHOTO_BYTES
        errors.add(:photos, "must be smaller than 10 MB")
      end
    end
  end
end
