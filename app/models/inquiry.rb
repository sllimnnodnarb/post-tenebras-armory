class Inquiry < ApplicationRecord
  STATUSES = %w[new contacted closed].freeze
  SERVICES = [
    "Custom Rifle Builds",
    "FFL Transfers",
    "Rifle & Pistol Sales",
    "Suppressors",
    "Accessories",
    "Custom Match Ammunition",
    "Professional Certified Cerakote",
    "Laser Etching, Engraving & Porting",
    "And More",
    "Other"
  ].freeze

  belongs_to :product, optional: true

  # Hidden field filled only by bots. Not persisted.
  attr_accessor :website

  validates :name, :email, :message, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :status, inclusion: { in: STATUSES }
  validates :service, inclusion: { in: SERVICES }, allow_blank: true

  before_validation :assign_default_status, on: :create

  scope :newest_first, -> { order(created_at: :desc, id: :desc) }
  scope :fresh, -> { where(status: "new") }

  def self.recipient_email
    ENV["INQUIRY_EMAIL"].presence || "info@posttenebrasarmory.com"
  end

  def honeypot_filled?
    website.present?
  end

  private

  def assign_default_status
    self.status = "new" if status.blank?
  end
end
