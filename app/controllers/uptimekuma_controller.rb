class UptimekumaController < DevopsController
  def index
    @devops_setting = DevopsSetting.find_or_initialize_by(project_id: @project.id)
    
    if @devops_setting.uptimekuma_enabled?
      client = @devops_setting.uptimekuma_client
      config = @devops_setting.uptimekuma_config
      
      @monitors = client.monitors
      @status_summary = client.status_summary
      @status_pages = client.status_pages if config['show_status_pages']
    end
  rescue => e
    flash[:error] = "UptimeKuma Fehler: #{e.message}"
    Rails.logger.error "UptimeKuma Controller Error: #{e.message}\n#{e.backtrace.join("\n")}"
  end
end

