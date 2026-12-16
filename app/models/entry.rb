class Entry < ApplicationRecord
  belongs_to :graph
  belongs_to :activity, optional: true

  validates :logged_on, presence: true, uniqueness: { scope: :graph_id },
    comparison: { less_than_or_equal_to: ->(_entry) { Date.current }, message: "can't be in the future" }

  with_options if: -> { graph&.mode_count? } do
    validates :count, numericality: { only_integer: true, greater_than: 0 }
    validates :activity, absence: true
  end

  with_options if: -> { graph&.mode_activity? } do
    validates :activity, presence: true
    validates :count, absence: true
  end

  validate :activity_belongs_to_graph

  def color
    graph.mode_activity? ? activity.color : graph.color
  end

  def label
    graph.mode_activity? ? activity.name : count.to_s
  end

  private
    def activity_belongs_to_graph
      errors.add(:activity, "must belong to this graph") if activity && activity.graph_id != graph_id
    end
end
