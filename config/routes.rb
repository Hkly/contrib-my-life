Rails.application.routes.draw do
  resource :session
  resource :registration, only: %i[ new create ]
  resource :settings, only: %i[ edit update ]
  resource :install, only: :show
  resource :today, only: :show, controller: "today"
  resource :today_layout, only: :update
  resources :passwords, param: :token

  resources :graphs do
    resources :activities, only: %i[ new create edit update destroy ]
    resources :entries, param: :date, only: %i[ edit update destroy ]
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "today#show"
end
