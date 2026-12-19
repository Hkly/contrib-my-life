class AddEmojiToGraphs < ActiveRecord::Migration[8.1]
  def change
    add_column :graphs, :emoji, :string
  end
end
