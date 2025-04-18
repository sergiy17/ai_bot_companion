class CreateMessages < ActiveRecord::Migration[8.0]
  def change
    create_table :messages do |t|
      t.references :companion, null: false, foreign_key: true
      t.text :content
      t.boolean :is_user

      t.timestamps
    end
  end
end
