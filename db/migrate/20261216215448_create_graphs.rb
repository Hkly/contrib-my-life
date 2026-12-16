class CreateGraphs < ActiveRecord::Migration[8.1]
  def change
    create_table :graphs do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.string :mode, null: false, default: "count"
      t.string :color, null: false, default: "#216e39"

      t.timestamps
    end
  end
end
