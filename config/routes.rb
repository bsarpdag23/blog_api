Rails.application.routes.draw do
  # 🚀 WebSocket tünel giriş kapısı
  mount ActionCable.server => '/cable'

  post '/auth/register', to: 'authentication#register'
  post '/auth/login', to: 'authentication#login'

  # 🚀 Gönderi (Post) ve Altındaki Bağımlı Yapılar
  resources :posts, only: [:index, :show, :create] do
    resources :comments, only: [:index, :create]
    # 🌟 BURASI ÇOK KRİTİK: create (POST) ve destroy (DELETE) olarak iki ayrı rota var!
    resources :likes, only: [:create, :destroy]
  end

  # 🚀 Yorumların Kendisine Bağlı Olan Polymorphic Beğeni Rotaları
  resources :comments, only: [] do
    resources :likes, only: [:create, :destroy]
  end

  get "up" => "rails/health#show", as: :rails_health_check

  resources :messages, only: [:index]
  resources :users, only: [:index]
end