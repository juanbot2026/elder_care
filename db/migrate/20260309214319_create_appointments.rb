class CreateAppointments < ActiveRecord::Migration[8.1]
  def change
    create_table :appointments do |t|
      t.string :title
      t.string :location
      t.datetime :scheduled_at
      t.text :notes
      t.references :elder, null: false, foreign_key: true

      t.timestamps
    end
  end
end
