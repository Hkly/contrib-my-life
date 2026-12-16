class Activity < ApplicationRecord
  include HexColor

  belongs_to :graph
  has_many :entries, dependent: :destroy

  validates :name, presence: true, uniqueness: { scope: :graph_id }
end
