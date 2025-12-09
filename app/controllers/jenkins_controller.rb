class JenkinsController < DevopsController
  def index
    @devops_setting = DevopsSetting.find_or_initialize_by(project_id: @project.id)
    
    if @devops_setting.jenkins_enabled?
      client = @devops_setting.jenkins_client
      config = @devops_setting.jenkins_config
      
      @job_name = config['job_name']
      
      if @job_name
        @job = client.job(@job_name)
        @failed_jobs = client.failed_jobs.select { |j| j['name'] == @job_name }
        @last_builds = client.last_builds(@job_name)
      else
        @all_jobs = client.jobs
        @failed_jobs = client.failed_jobs
      end
    end
  rescue => e
    flash[:error] = "Jenkins Fehler: #{e.message}"
    Rails.logger.error "Jenkins Controller Error: #{e.message}\n#{e.backtrace.join("\n")}"
  end
end

