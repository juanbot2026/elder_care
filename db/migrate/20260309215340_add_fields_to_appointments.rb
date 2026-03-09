class AddFieldsToAppointments < ActiveRecord::Migration[8.1]
  def change
    add_column :appointments, :date, :date
    add_column :appointments, :time, :string
    add_column :appointments, :doctor_name, :string
    add_column :appointments, :reminder_sent, :boolean
  end
end
