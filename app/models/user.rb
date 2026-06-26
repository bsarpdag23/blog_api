class User < ApplicationRecord
  # 🚀 bcrypt sihrini açar: password ve password_confirmation alanlarını yönetir, şifreyi hash'ler.
  has_secure_password

   # 📬 Mesajlaşma İlişkileri (Şemandaki çift ok)
  has_many :sent_messages, class_name: 'Message', foreign_key: 'sender_id', dependent: :destroy
  has_many :received_messages, class_name: 'Message', foreign_key: 'receiver_id', dependent: :destroy

  has_many :posts, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :likes, dependent: :destroy


  # Emniyet Kuralları (Validations)
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :username, presence: true, uniqueness: true, length: { minimum: 3 }
end