class GitlabController < DevopsController
  def index
    @devops_setting = DevopsSetting.find_or_initialize_by(project_id: @project.id)
    
    if @devops_setting.gitlab_enabled?
      client = @devops_setting.gitlab_client
      config = @devops_setting.gitlab_config
      
      @project_id = config['project_id']
      
      if @project_id
        @commits = client.commits(@project_id, branch: config['branch'] || 'main')
        @merge_requests = client.merge_requests(@project_id)
        @pipelines = client.pipelines(@project_id, status: 'failed')
        @issues = client.issues(@project_id)
      end
    end
  rescue => e
    flash[:error] = "GitLab Fehler: #{e.message}"
    Rails.logger.error "GitLab Controller Error: #{e.message}\n#{e.backtrace.join("\n")}"
  end
end

