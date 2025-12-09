module RedmineDevops
  module Hooks
    class ViewProjectsFormHook < Redmine::Hook::ViewListener
      render_on :view_projects_form, partial: 'projects/devops_settings'
    end

    class ViewIssuesShowDetailsBottomHook < Redmine::Hook::ViewListener
      render_on :view_issues_show_details_bottom, partial: 'issues/commit_references'
    end
  end
end

