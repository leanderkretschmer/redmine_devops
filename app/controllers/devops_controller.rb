class DevopsController < ApplicationController
  before_action :find_project
  before_action :authorize

  def index
    @devops_setting = DevopsSetting.find_or_initialize_by(project_id: @project.id)
  end

  private

  def find_project
    @project = Project.find(params[:project_id])
  rescue ActiveRecord::RecordNotFound
    render_404
  end

  def authorize
    unless @project.module_enabled?(:devops)
      render_403
      return false
    end
  end
end

