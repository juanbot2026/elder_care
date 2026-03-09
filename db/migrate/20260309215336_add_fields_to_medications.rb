class AddFieldsToMedications < ActiveRecord::Migration[8.1]
  def change
    add_column :medications, :start_date, :date
    add_column :medications, :end_date, :date
    add_column :medications, :active, :boolean
  end
end
