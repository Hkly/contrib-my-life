class Activity < ApplicationRecord
  include HexColor

  belongs_to :graph
  has_many :entries, dependent: :destroy

  # Starting colors for activities added with a new graph, so each one looks different.
  DEFAULT_COLORS = %w[ #8250df #cf222e #0969da #bf8700 #1a7f37 #bc4c00 #bf3989 ].freeze

  validates :name, presence: true, uniqueness: { scope: :graph_id, case_sensitive: false }

  normalizes :name, with: ->(name) { name.strip }
end
