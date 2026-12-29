Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  # Public HTML for App Store Support / Privacy / Marketing URLs
  root "site#home"
  get "support", to: "site#support"
  get "privacy", to: "site#privacy"
  get "contact", to: "site#contact"
  get "i/:token", to: "site#invite", as: :deck_invite

  namespace :api do
    get :health, to: "health#show"
    get :app_config, to: "app_config#show"
    get :translations, to: "translations#index"
    get "translations/status", to: "translations#status"

    post "auth/apple", to: "auth#apple"

    get "users/me", to: "users#me"
    patch "users/me", to: "users#update"
    delete "users/me", to: "users#destroy"
    get "users/me/feedback", to: "feedback#index"
    post "feedback", to: "app_feedbacks#create"

    resources :friendships, only: %i[index create destroy] do
      member do
        post :accept
      end
    end

    get "friends/:user_id/bundles", to: "friend_bundles#index"
    post "friends/:user_id/bundles", to: "friend_bundles#create"

    resources :bundles, only: %i[create show update destroy] do
      collection do
        get :mine
      end
      member do
        post :share
        post :invite_link
      end
    end

    post "invites/:token/claim", to: "invites#claim"

    resources :bundle_shares, only: %i[index] do
      member do
        post :accept
      end
    end

    resources :review_sessions, only: %i[create show] do
      collection do
        get :pending
      end
      member do
        post :join
        patch :end, action: :end_session
        patch :state, action: :update_state
        get :marks
        post :marks, action: :create_mark
      end
    end

    delete "session_marks/:id", to: "session_marks#destroy"
    patch "session_marks/:id", to: "session_marks#update"

    resources :mushaf_marks, only: %i[index create update destroy] do
      resources :heats, only: %i[index create]
    end

    resources :journal_entries, only: %i[index create update]
    resources :verse_notes, only: %i[index create]

    get "scan_layouts/:mushaf_key", to: "scan_layouts#index"
    get "scan_layouts/:mushaf_key/statuses", to: "scan_layouts#statuses"
    put "scan_layouts/:mushaf_key/:page/status", to: "scan_layouts#update_status"
    get "scan_layouts/:mushaf_key/:page", to: "scan_layouts#show"
    put "scan_layouts/:mushaf_key/:page", to: "scan_layouts#update"

    get "messages/unread_count", to: "messages#unread_count"
    resources :messages, only: %i[index create show] do
      member do
        post :read
      end
    end
  end
end
