class CreateActivities < ActiveRecord::Migration[8.1]
  def change
    create_table :activities do |t|
      t.references :graph, null: false, foreign_key: true
      t.string :name, null: false
      t.string :color, null: false

      t.timestamps
    end

    add_index :activities, [ :graph_id, :name ], unique: true
  end
end
