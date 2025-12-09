module RedmineDevops
  class CommitParser
    def self.parse_and_link_commits(project, commits, repository_type, repository_url)
      return unless project.module_enabled?(:devops)

      commits.each do |commit_data|
        commit_hash = extract_commit_hash(commit_data, repository_type)
        message = extract_message(commit_data, repository_type)
        author = extract_author(commit_data, repository_type)
        committed_at = extract_date(commit_data, repository_type)

        next unless commit_hash && message

        # Finde Ticket-Referenzen in der Commit-Message
        ticket_ids = CommitReference.parse_commit_message(message, project)

        ticket_ids.each do |ticket_id|
          issue = Issue.find_by(id: ticket_id, project_id: project.id)
          next unless issue

          # Erstelle oder aktualisiere Commit-Referenz
          CommitReference.find_or_create_by(
            project_id: project.id,
            commit_hash: commit_hash,
            repository_type: repository_type,
            repository_url: repository_url
          ) do |ref|
            ref.issue_id = issue.id
            ref.author_name = author
            ref.message = message
            ref.committed_at = committed_at
          end
        end
      end
    end

    private

    def self.extract_commit_hash(commit_data, repository_type)
      case repository_type
      when 'github'
        commit_data['sha']
      when 'gitlab'
        commit_data['id']
      else
        nil
      end
    end

    def self.extract_message(commit_data, repository_type)
      case repository_type
      when 'github'
        commit_data['commit']['message']
      when 'gitlab'
        commit_data['message']
      else
        nil
      end
    end

    def self.extract_author(commit_data, repository_type)
      case repository_type
      when 'github'
        commit_data['commit']['author']['name']
      when 'gitlab'
        commit_data['author_name']
      else
        nil
      end
    end

    def self.extract_date(commit_data, repository_type)
      case repository_type
      when 'github'
        Time.parse(commit_data['commit']['author']['date']) rescue nil
      when 'gitlab'
        Time.parse(commit_data['created_at']) rescue nil
      else
        nil
      end
    end
  end
end

