class DevopsSetting < ActiveRecord::Base
  belongs_to :project

  validates :project_id, presence: true, uniqueness: true

  # GitHub Settings
  serialize :github_config, Hash
  # GitLab Settings
  serialize :gitlab_config, Hash
  # Jenkins Settings
  serialize :jenkins_config, Hash
  # Zabbix Settings
  serialize :zabbix_config, Hash
  # UptimeKuma Settings
  serialize :uptimekuma_config, Hash

  def github_enabled?
    github_config.present? && github_config['enabled'] == true
  end

  def gitlab_enabled?
    gitlab_config.present? && gitlab_config['enabled'] == true
  end

  def jenkins_enabled?
    jenkins_config.present? && jenkins_config['enabled'] == true
  end

  def zabbix_enabled?
    zabbix_config.present? && zabbix_config['enabled'] == true
  end

  def uptimekuma_enabled?
    uptimekuma_config.present? && uptimekuma_config['enabled'] == true
  end

  def github_client
    return nil unless github_enabled?
    RedmineDevops::ApiClients::GitHubClient.new(
      token: github_config['token'],
      base_url: github_config['base_url'] || 'https://api.github.com'
    )
  end

  def gitlab_client
    return nil unless gitlab_enabled?
    RedmineDevops::ApiClients::GitLabClient.new(
      token: gitlab_config['token'],
      base_url: gitlab_config['base_url']
    )
  end

  def jenkins_client
    return nil unless jenkins_enabled?
    RedmineDevops::ApiClients::JenkinsClient.new(
      username: jenkins_config['username'],
      api_token: jenkins_config['api_token'],
      base_url: jenkins_config['base_url']
    )
  end

  def zabbix_client
    return nil unless zabbix_enabled?
    RedmineDevops::ApiClients::ZabbixClient.new(
      username: zabbix_config['username'],
      password: zabbix_config['password'],
      base_url: zabbix_config['base_url']
    )
  end

  def uptimekuma_client
    return nil unless uptimekuma_enabled?
    RedmineDevops::ApiClients::UptimeKumaClient.new(
      api_token: uptimekuma_config['api_token'],
      base_url: uptimekuma_config['base_url']
    )
  end
end

