class CreateEntries < ActiveRecord::Migration[8.1]
  def change
    create_table :entries do |t|
      t.references :graph, null: false, foreign_key: true
      t.references :activity, foreign_key: true
      t.date :logged_on, null: false
      t.integer :count

      t.timestamps
    end

    add_index :entries, [ :graph_id, :logged_on ], unique: true
  end
end
