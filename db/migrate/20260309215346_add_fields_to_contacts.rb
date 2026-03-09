class AddFieldsToContacts < ActiveRecord::Migration[8.1]
  def change
    add_column :contacts, :address, :text
    add_column :contacts, :is_emergency_contact, :boolean
    add_column :contacts, :notes, :text
  end
end
