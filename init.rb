require 'redmine'

Redmine::Plugin.register :redmine_devops do
  name 'Redmine DevOps Plugin'
  author 'Leander Kretschmer'
  description 'Integration von GitHub, GitLab, Jenkins, Zabbix und UptimeKuma in Redmine'
  version '1.0.0'
  url 'https://github.com/LeanderKretschmer/redmine_devops'
  author_url 'https://github.com/LeanderKretschmer'

  # Projektmodul aktivieren
  project_module :devops do
    permission :view_devops, {
      devops: [:index, :show],
      github: [:index, :show],
      gitlab: [:index, :show],
      jenkins: [:index, :show],
      zabbix: [:index, :show],
      uptimekuma: [:index, :show]
    }
    permission :manage_devops, {
      devops_settings: [:create, :update, :destroy, :test_connection]
    }
  end

  # Projekt-Einstellungen Tab hinzufügen
  settings partial: 'settings/devops_settings', default: {}
end

# Lade Patches und Hooks
Rails.configuration.to_prepare do
  require_dependency 'redmine_devops'
  require_dependency 'redmine_devops/project_patch'
  require_dependency 'redmine_devops/issue_patch'
  require_dependency 'redmine_devops/project_settings_patch'
  require_dependency 'redmine_devops/hooks'
  require_dependency 'redmine_devops/commit_parser'
  
  # Lade API Clients
  Dir[File.join(File.dirname(__FILE__), 'lib/api_clients/*.rb')].each { |f| require_dependency f }
end

