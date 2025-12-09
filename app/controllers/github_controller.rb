class GithubController < DevopsController
  def index
    @devops_setting = DevopsSetting.find_or_initialize_by(project_id: @project.id)
    
    if @devops_setting.github_enabled?
      client = @devops_setting.github_client
      config = @devops_setting.github_config
      
      @owner = config['owner']
      @repo = config['repository']
      
      if @owner && @repo
        @commits = client.commits(@owner, @repo, branch: config['branch'] || 'main')
        @pull_requests = client.pull_requests(@owner, @repo)
        @issues = client.issues(@owner, @repo)
        @workflows = client.workflows(@owner, @repo)
      end
    end
  rescue => e
    flash[:error] = "GitHub Fehler: #{e.message}"
    Rails.logger.error "GitHub Controller Error: #{e.message}\n#{e.backtrace.join("\n")}"
  end
end

