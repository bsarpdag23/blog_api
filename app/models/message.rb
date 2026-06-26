class Message < ApplicationRecord
  # 🚀 Şemadaki iki okun da User tablosuna gittiği o özel yer:
  belongs_to :sender, class_name: "User"
  belongs_to :receiver, class_name: "User"

  validates :body, presence: true
end