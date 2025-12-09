class CommitReference < ActiveRecord::Base
  belongs_to :project
  belongs_to :issue, optional: true

  validates :project_id, presence: true
  validates :commit_hash, presence: true
  validates :repository_type, presence: true, inclusion: { in: %w[github gitlab] }
  validates :repository_url, presence: true

  scope :for_project, ->(project) { where(project_id: project.id) }
  scope :for_issue, ->(issue) { where(issue_id: issue.id) }
  scope :recent, -> { order(created_at: :desc) }

  def self.parse_commit_message(message, project)
    # Suche nach Ticket-Referenzen im Format: #123, PROJ-123, etc.
    ticket_pattern = /(?:^|\s)(?:#|#{project.identifier}-)(\d+)/i
    matches = message.scan(ticket_pattern)
    
    matches.flatten.map(&:to_i).uniq
  end

  def commit_url
    case repository_type
    when 'github'
      "#{repository_url}/commit/#{commit_hash}"
    when 'gitlab'
      "#{repository_url}/-/commit/#{commit_hash}"
    else
      repository_url
    end
  end
end

