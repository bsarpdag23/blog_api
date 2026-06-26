class CreateLikes < ActiveRecord::Migration[8.1]
  def change
    create_table :likes do |t|
      t.references :user, null: false, foreign_key: true
      t.references :likeable, polymorphic: true, null: false

      t.timestamps
    end
    # 🚀 Çizdiğin şemadaki Unique(user_id, likeable_id, likeable_type) kuralı:
    add_index :likes, [:user_id, :likeable_id, :likeable_type], unique: true
  end
end
