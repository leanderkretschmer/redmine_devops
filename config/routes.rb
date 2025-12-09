RedmineApp::Application.routes.draw do
  resources :projects do
    member do
      get 'devops', to: 'devops#index'
      get 'devops/github', to: 'github#index'
      get 'devops/gitlab', to: 'gitlab#index'
      get 'devops/jenkins', to: 'jenkins#index'
      get 'devops/zabbix', to: 'zabbix#index'
      get 'devops/uptimekuma', to: 'uptimekuma#index'
    end
  end

  resources :devops_settings, only: [:create, :update, :destroy] do
    collection do
      post 'test_connection'
    end
  end
end

