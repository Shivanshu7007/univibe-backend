Rails.application.routes.draw do
  mount ActionCable.server => "/cable"

  get "up" => "rails/health#show", as: :rails_health_check

  namespace :admin do
    get "login", to: "sessions#new"
    post "login", to: "sessions#create"
    delete "logout", to: "sessions#destroy"
    root "dashboard#index"
    resources :colleges, only: %i[index show]
    resources :users, only: %i[index show edit update destroy] do
      member do
        patch :verify
      end
    end
    resources :admin_users, only: %i[index new create show edit update destroy]
    resources :campus_posts, only: %i[index show edit update destroy]
    resources :campus_events, only: %i[index new create] do
      collection do
        get :college_search
      end
    end
    resources :reports, only: %i[index show edit update destroy]
    resources :student_id_verifications, only: %i[index show update]
  end

  namespace :api do
    namespace :v1 do
      get "universities", to: "universities#index"

      post "auth/send_verification_code", to: "auth#send_verification_code"
      post "auth/verify_code", to: "auth#verify_code"
      post "auth/reactivate", to: "auth#reactivate"
      post "auth/preview_student_id", to: "auth#preview_student_id"
      post "auth/register", to: "auth#register"
      post "auth/login", to: "auth#login"

      get "me", to: "profiles#show"
      patch "me", to: "profiles#update"
      post "me/push_token", to: "profiles#register_push_token"
      delete "me/push_token", to: "profiles#unregister_push_token"
      patch "me/deactivate", to: "profiles#deactivate"
      delete "me", to: "profiles#destroy"
      get "me/student_id_verification", to: "student_id_verifications#show"
      post "me/student_id_verification/preview", to: "student_id_verifications#preview"
      post "me/student_id_verification", to: "student_id_verifications#create"

      get "discover", to: "discover#index"
      post "discover/swipes", to: "discover#create_swipe"

      get "likes", to: "matches#likes_received"
      get "matches", to: "matches#index"
      patch "matches/:id/unmatch", to: "matches#unmatch"

      resources :users, only: :show do
        member do
          post :report, to: "user_reports#create"
        end
      end

      resources :conversations, only: %i[index show] do
        member do
          patch :read
        end
        resources :messages, only: :create
      end

      resources :campus_posts, only: %i[index create] do
        member do
          get :likes, to: "campus_post_likes#index"
          post :likes, to: "campus_post_likes#create"
        end

        resources :comments, only: %i[index create], controller: "campus_post_comments"
      end
      resources :campus_events, only: :index do
        member do
          post :rsvp
        end
      end
    end
  end
end
