Rails.application.routes.draw do
  devise_for :users

  namespace :api do
    post "auth/login", to: "auth#login"
    post "auth/register", to: "auth#register"

    # Flat routes - medications
    resources :medications, only: [:index, :create, :show, :update, :destroy]
    
    # Flat routes - appointments  
    resources :appointments, only: [:index, :create, :show, :update, :destroy]
    
    # Flat routes - contacts
    resources :contacts, only: [:index, :create, :show, :update, :destroy]

    # Nested routes (require elder_id)
    resources :elders do
      resources :medications
      resources :appointments
      resources :contacts
    end

    resources :caregivers
    resources :reminders
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
