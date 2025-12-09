class ZabbixController < DevopsController
  def index
    @devops_setting = DevopsSetting.find_or_initialize_by(project_id: @project.id)
    
    if @devops_setting.zabbix_enabled?
      client = @devops_setting.zabbix_client
      config = @devops_setting.zabbix_config
      
      @host_filter = config['host_filter'] || {}
      @hosts = client.hosts(filter: @host_filter)
      @problems = client.problems(hostids: @hosts.map { |h| h['hostid'] })
      @host_groups = client.host_groups
    end
  rescue => e
    flash[:error] = "Zabbix Fehler: #{e.message}"
    Rails.logger.error "Zabbix Controller Error: #{e.message}\n#{e.backtrace.join("\n")}"
  end
end

