class Product < ApplicationRecord
  MAX_PHOTO_BYTES = 10.megabytes
  ALLOWED_PHOTO_TYPES = %w[image/jpeg image/png image/webp image/gif].freeze

  has_many_attached :photos, dependent: :purge_later
  has_many :inquiries, dependent: :nullify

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

  def cerakote_finish_options?
    name.to_s.match?(/vincens tenebras/i)
  end

  def detail_items
    list_items(description)
  end

  def variation_items
    list_items(variations)
  end

  def detail_item_parts(item)
    label, value = item.split(":", 2).map(&:strip)
    return [ nil, item ] if label.blank? || value.nil?

    [ label, value ]
  end

  private

  def list_items(text)
    text.to_s.split(/[,•\r\n]+/).map(&:strip).reject(&:blank?)
  end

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
