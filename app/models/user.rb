class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :graphs, dependent: :destroy

  enum :theme, { system: "system", light: "light", dark: "dark" }, prefix: true, validate: true
  enum :today_layout, { cards: "cards", compact: "compact" }, prefix: true, validate: true

  normalizes :email_address, with: ->(e) { e.strip.downcase }
  # Browsers report IANA names ("America/Los_Angeles"); prefer the Rails name so time_zone_select can preselect it.
  normalizes :time_zone, with: ->(tz) { tz.blank? ? "UTC" : ActiveSupport::TimeZone::MAPPING.key(tz.strip) || tz.strip }

  validates :email_address, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 8 }, allow_nil: true
  validate :time_zone_must_exist

  private
    def time_zone_must_exist
      errors.add(:time_zone, "is not a valid time zone") unless ActiveSupport::TimeZone[time_zone]
    end
end
