Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token

  get "up" => "rails/health#show", as: :rails_health_check

  mount MissionControl::Jobs::Engine, at: "/jobs"

  root "dashboard#show"
  get "dashboard", to: "dashboard#show"

  resources :products, except: [:show] do
    resources :variants, only: [:new, :create, :edit, :update, :destroy, :show] do
      member do
        get :images
        get :features
        post :copy
      end
      resources :features, only: [:new, :destroy] do
        member do
          get :update_characteristics
        end
      end
      resources :varbinds, only: [:new, :create, :edit, :update, :destroy]
      resources :images, only: [:create, :destroy] do
        collection do
          post :attach
          patch :reorder
        end
        member do
          patch :make_main
        end
      end
    end
  end

  resources :images, only: [] do
    collection do
      post :upload
    end
  end

  resources :properties do
    collection do
      get :characteristics
      post :search
    end
    resources :characteristics, only: [:new, :create, :edit, :update, :destroy]
  end
  resources :characteristics, only: [:new, :destroy] do
    collection do
      post :search
    end
  end

  resources :catalog_imports, only: %i[index new create show]
  resources :catalog_import_reviews, only: %i[index destroy] do
    member do
      post :attach
      post :create_product
    end
  end

  resources :ozons
  resources :wbs
  resources :mvideos

  resources :orders, only: [:index, :show] do
    collection do
      post :sync_ozon
      post :sync_wb
    end
  end

  resources :production_orders, only: [:index, :show, :create] do
    member do
      get :download_summary
      get :download_detail
      post :send_email
    end
  end

  resources :exports do
    resources :export_columns, only: [:new, :create, :edit, :update, :destroy]
    member do
      post :run
    end
  end

  resources :email_deliveries, only: [:index, :show]
end
