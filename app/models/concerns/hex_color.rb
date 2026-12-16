module HexColor
  extend ActiveSupport::Concern

  FORMAT = /\A#\h{6}\z/

  included do
    normalizes :color, with: ->(color) { color.strip.downcase }
    validates :color, format: { with: FORMAT, message: "must be a hex color like #216e39" }
  end
end
