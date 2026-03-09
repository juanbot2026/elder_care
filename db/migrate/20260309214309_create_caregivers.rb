class CreateCaregivers < ActiveRecord::Migration[8.1]
  def change
    create_table :caregivers do |t|
      t.string :name
      t.string :relationship
      t.string :phone
      t.references :user, null: false, foreign_key: true
      t.references :elder, null: false, foreign_key: true

      t.timestamps
    end
  end
end
