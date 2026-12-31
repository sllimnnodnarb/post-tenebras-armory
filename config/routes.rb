Rails.application.routes.draw do
  get "products/show"
  devise_for :users
  root "home#index"

  namespace :admin do
    resources :products
  end
  
  resources :products, only: [:show]
end