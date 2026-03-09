class CreateElders < ActiveRecord::Migration[8.1]
  def change
    create_table :elders do |t|
      t.string :name
      t.date :birth_date
      t.text :address
      t.string :phone
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
