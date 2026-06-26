class Like < ApplicationRecord
  belongs_to :user
  
  # 🚀 Tek bir id ve type üzerinden hem Post'a hem Comment'e bağlanabilme sihirbazlığı
  belongs_to :likeable, polymorphic: true

  # 🛡️ 3'lü Composite Unique doğrulaması (Backend seviyesindeki emniyet kilidi)
  validates :user_id, uniqueness: { scope: [:likeable_id, :likeable_type], message: "Bunu zaten beğendiniz." }
end