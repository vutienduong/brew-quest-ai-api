Rails.application.routes.draw do
  devise_for :users
  
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by uptime monitors and load balancers.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"

  namespace :api do
    namespace :v1 do
      get 'users/show'
      get 'users/update'
      get 'users/dashboard'
      resources :beers, only: [:index, :show]
      resources :recommendations, only: [:index, :create]
      resources :chat_messages, only: [:index, :create]
      resources :forum_posts, only: [:index, :show, :create, :update, :destroy]
      resources :notifications, only: [:index] do
        member do
          patch :mark_as_read
        end
        collection do
          post :enable_push
          get :preferences
          patch :preferences, action: :update_preferences
        end
      end
      resources :ratings, only: [:index, :create] do
        collection do
          get :analyze_preferences
        end
      end
      
      # User profile and dashboard
      get 'profile', to: 'users#show'
      patch 'profile', to: 'users#update'
      get 'dashboard', to: 'users#dashboard'
    end
  end
end
