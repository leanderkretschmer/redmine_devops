class DevopsSettingsController < ApplicationController
  before_action :find_project
  before_action :authorize

  def create
    @devops_setting = DevopsSetting.find_or_initialize_by(project_id: @project.id)
    
    if @devops_setting.update(devops_setting_params)
      flash[:notice] = 'DevOps-Einstellungen gespeichert'
    else
      flash[:error] = 'Fehler beim Speichern der Einstellungen'
    end
    
    redirect_to project_devops_path(@project)
  end

  def update
    @devops_setting = DevopsSetting.find_or_initialize_by(project_id: @project.id)
    
    if @devops_setting.update(devops_setting_params)
      flash[:notice] = 'DevOps-Einstellungen aktualisiert'
    else
      flash[:error] = 'Fehler beim Aktualisieren der Einstellungen'
    end
    
    redirect_to project_devops_path(@project)
  end

  def destroy
    @devops_setting = DevopsSetting.find_by(project_id: @project.id)
    @devops_setting&.destroy
    
    flash[:notice] = 'DevOps-Einstellungen gelöscht'
    redirect_to project_devops_path(@project)
  end

  def test_connection
    @devops_setting = DevopsSetting.find_or_initialize_by(project_id: @project.id)
    
    # Aktualisiere die Einstellungen temporär für den Test
    @devops_setting.assign_attributes(devops_setting_params) if params[:devops_setting]
    
    service = params[:service]
    
    result = case service
    when 'github'
      @devops_setting.github_client&.test_connection
    when 'gitlab'
      @devops_setting.gitlab_client&.test_connection
    when 'jenkins'
      @devops_setting.jenkins_client&.test_connection
    when 'zabbix'
      @devops_setting.zabbix_client&.test_connection
    when 'uptimekuma'
      @devops_setting.uptimekuma_client&.test_connection
    end
    
    render json: result || { success: false, message: 'Service nicht konfiguriert' }
  end

  private

  def find_project
    @project = Project.find(params[:project_id])
  rescue ActiveRecord::RecordNotFound
    render_404
  end

  def authorize
    unless @project.module_enabled?(:devops) && User.current.allowed_to?(:manage_devops, @project)
      render_403
      return false
    end
  end

  def devops_setting_params
    params.require(:devops_setting).permit(
      github_config: [:enabled, :token, :base_url, :owner, :repository, :branch],
      gitlab_config: [:enabled, :token, :base_url, :project_id, :branch],
      jenkins_config: [:enabled, :username, :api_token, :base_url, :job_name],
      zabbix_config: [:enabled, :username, :password, :base_url, :host_filter],
      uptimekuma_config: [:enabled, :api_token, :base_url, :show_status_pages]
    )
  end
end

