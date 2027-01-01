Rails.application.routes.draw do
  get "products/show"
  devise_for :users
  root "home#index"

  namespace :admin do
    resources :products
    resources :inquiries, only: [:index, :show, :update, :destroy]
  end

  resources :inquiries, only: [:create]
  resources :products, only: [:show]
end