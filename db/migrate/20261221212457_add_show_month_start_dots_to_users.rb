class AddShowMonthStartDotsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :show_month_start_dots, :boolean, default: false, null: false
  end
end
