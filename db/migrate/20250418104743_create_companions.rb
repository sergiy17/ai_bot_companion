class CreateCompanions < ActiveRecord::Migration[8.0]
  def change
    create_table :companions do |t|
      t.references :user, null: false, foreign_key: true
      t.jsonb :personality_traits

      t.timestamps
    end
  end
end
