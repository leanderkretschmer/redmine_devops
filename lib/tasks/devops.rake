namespace :redmine do
  namespace :devops do
    desc 'Synchronisiere Commits mit Tickets'
    task sync_commits: :environment do
      puts "Starte Commit-Synchronisation..."
      
      Project.where(id: DevopsSetting.select(:project_id)).each do |project|
        next unless project.module_enabled?(:devops)
        
        setting = DevopsSetting.find_by(project_id: project.id)
        next unless setting

        # GitHub Sync
        if setting.github_enabled?
          begin
            client = setting.github_client
            config = setting.github_config
            if config['owner'] && config['repository']
              commits = client.commits(config['owner'], config['repository'], branch: config['branch'] || 'main')
              RedmineDevops::CommitParser.parse_and_link_commits(
                project,
                commits,
                'github',
                "https://github.com/#{config['owner']}/#{config['repository']}"
              )
              puts "  GitHub: #{commits.length} Commits für Projekt #{project.name} verarbeitet"
            end
          rescue => e
            puts "  Fehler bei GitHub Sync für Projekt #{project.name}: #{e.message}"
          end
        end

        # GitLab Sync
        if setting.gitlab_enabled?
          begin
            client = setting.gitlab_client
            config = setting.gitlab_config
            if config['project_id']
              commits = client.commits(config['project_id'], branch: config['branch'] || 'main')
              project_data = client.project(config['project_id'])
              repository_url = project_data['web_url'] if project_data
              RedmineDevops::CommitParser.parse_and_link_commits(
                project,
                commits,
                'gitlab',
                repository_url || config['base_url']
              )
              puts "  GitLab: #{commits.length} Commits für Projekt #{project.name} verarbeitet"
            end
          rescue => e
            puts "  Fehler bei GitLab Sync für Projekt #{project.name}: #{e.message}"
          end
        end
      end
      
      puts "Commit-Synchronisation abgeschlossen."
    end
  end
end

