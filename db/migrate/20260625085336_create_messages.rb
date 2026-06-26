class CreateMessages < ActiveRecord::Migration[8.0]
  def change
    create_table :messages do |t|
      t.integer :sender_id, null: false
      t.integer :receiver_id, null: false
      t.text :body, null: false
      t.boolean :is_read, default: false # Yeni mesajlar okunmadı başlar

      t.timestamps # created_at burayı kapsar
    end

    add_index :messages, :sender_id
    add_index :messages, :receiver_id
    
    # Bu id'lerin aslında User tablosuna bağlı olduğunu veritabanına dikte ediyoruz:
    add_foreign_key :messages, :users, column: :sender_id
    add_foreign_key :messages, :users, column: :receiver_id
  end
end