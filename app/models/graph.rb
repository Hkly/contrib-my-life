class Graph < ApplicationRecord
  include HexColor

  belongs_to :user
  has_many :activities, -> { order(:name) }, dependent: :destroy
  has_many :entries, dependent: :destroy

  enum :mode, { count: "count", activity: "activity" }, prefix: true, validate: true

  attr_readonly :mode

  accepts_nested_attributes_for :activities, reject_if: ->(attributes) { attributes["name"].blank? }

  EMOJI = /\p{Extended_Pictographic}|\p{Regional_Indicator}|\u20E3/

  validates :name, presence: true
  validate :emoji_is_single_emoji
  validate :activities_only_in_activity_mode
  validate :new_activity_names_are_unique

  normalizes :name, with: ->(name) { name.strip }
  normalizes :emoji, with: ->(emoji) { emoji.strip.presence }

  def display_name
    [ emoji, name ].compact.join(" ")
  end

  # The first default color no activity uses yet, so a new activity stands out.
  def next_activity_color
    used = activities.map(&:color)
    Activity::DEFAULT_COLORS.find { |color| used.exclude?(color) } || Activity::DEFAULT_COLORS[used.size % Activity::DEFAULT_COLORS.size]
  end

  # Most logged first. Ties keep the usual activity order.
  # Today doesn't count, so logging today doesn't move the activities around.
  def activities_by_recent_use(since: Date.current - 30)
    counts = entries.where(logged_on: since...Date.current).group(:activity_id).count
    activities.sort_by.with_index { |activity, index| [ -counts.fetch(activity.id, 0), index ] }
  end

  private
    def emoji_is_single_emoji
      return if emoji.nil?

      errors.add(:emoji, "must be a single emoji") unless emoji.grapheme_clusters.one? && emoji.match?(EMOJI)
    end

    def activities_only_in_activity_mode
      errors.add(:activities, "are only for activity graphs") if !mode_activity? && activities.any?(&:new_record?)
    end

    # Activity's uniqueness check only looks at saved rows, so catch duplicates
    # among activities added in the same form.
    def new_activity_names_are_unique
      names = activities.select(&:new_record?).map { |activity| activity.name.to_s.downcase }
      errors.add(:activities, "must have different names") if names.uniq.size < names.size
    end
end
