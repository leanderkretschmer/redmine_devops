module RedmineDevops
  module ProjectSettingsPatch
    def self.included(base)
      base.class_eval do
        alias_method :project_settings_tabs_without_devops, :project_settings_tabs
        
        def project_settings_tabs
          tabs = project_settings_tabs_without_devops
          if User.current.allowed_to?(:manage_devops, @project)
            tabs << {
              name: 'devops',
              action: :manage_devops,
              partial: 'projects/settings/devops',
              label: :label_devops
            }
          end
          tabs
        end
      end
    end
  end
end

# Hook in ProjectsController einbinden
unless ProjectsController.included_modules.include?(RedmineDevops::ProjectSettingsPatch)
  ProjectsController.send(:include, RedmineDevops::ProjectSettingsPatch)
end

