class AddTodayLayoutToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :today_layout, :string, default: "cards", null: false
  end
end
