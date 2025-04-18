Rails.application.routes.draw do
  devise_for :users
  root 'companions#new'
  resource :companion, only: [:new, :create]
  get 'chat', to: 'chats#index'
  post 'chat', to: 'chats#create'
end