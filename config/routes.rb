Rails.application.routes.draw do
  get "products/show"
  devise_for :users
  root "home#index"
  get "services", to: "services#show"

  namespace :admin do
    resources :products
    resources :inquiries, only: [:index, :show, :update, :destroy]
  end

  resources :inquiries, only: [:create]
  resources :products, only: [:show]
end