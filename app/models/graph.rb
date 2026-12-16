class Graph < ApplicationRecord
  include HexColor

  belongs_to :user
  has_many :activities, -> { order(:name) }, dependent: :destroy
  has_many :entries, dependent: :destroy

  enum :mode, { count: "count", activity: "activity" }, prefix: true, validate: true

  attr_readonly :mode

  validates :name, presence: true
end
