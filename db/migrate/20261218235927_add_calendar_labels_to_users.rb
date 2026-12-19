class AddCalendarLabelsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :show_day_labels, :boolean, default: true, null: false
    add_column :users, :show_month_labels, :boolean, default: true, null: false
  end
end
