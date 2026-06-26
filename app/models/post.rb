class Post < ApplicationRecord
  belongs_to :user
  has_many :comments, dependent: :destroy
  
  # 🚀 Polymorphic beğeni bağlantısı
  has_many :likes, as: :likeable, dependent: :destroy
end