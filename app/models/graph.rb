class Graph < ApplicationRecord
  include HexColor

  belongs_to :user
  has_many :activities, -> { order(:name) }, dependent: :destroy
  has_many :entries, dependent: :destroy

  enum :mode, { count: "count", activity: "activity" }, prefix: true, validate: true

  attr_readonly :mode

  EMOJI = /\p{Extended_Pictographic}|\p{Regional_Indicator}|\u20E3/

  validates :name, presence: true
  validate :emoji_is_single_emoji

  normalizes :emoji, with: ->(emoji) { emoji.strip.presence }

  def display_name
    [ emoji, name ].compact.join(" ")
  end

  private
    def emoji_is_single_emoji
      return if emoji.nil?

      errors.add(:emoji, "must be a single emoji") unless emoji.grapheme_clusters.one? && emoji.match?(EMOJI)
    end
end
