module RedmineDevops
  module ApiClients
    class GitHubClient
      attr_reader :token, :base_url

      def initialize(token:, base_url: 'https://api.github.com')
        @token = token
        @base_url = base_url
      end

      def repositories(owner)
        get("/orgs/#{owner}/repos")
      rescue => e
        Rails.logger.error "GitHub API Error: #{e.message}"
        []
      end

      def repository(owner, repo)
        get("/repos/#{owner}/#{repo}")
      rescue => e
        Rails.logger.error "GitHub API Error: #{e.message}"
        nil
      end

      def commits(owner, repo, branch: 'main', per_page: 10)
        get("/repos/#{owner}/#{repo}/commits", {
          sha: branch,
          per_page: per_page
        })
      rescue => e
        Rails.logger.error "GitHub API Error: #{e.message}"
        []
      end

      def pull_requests(owner, repo, state: 'open')
        get("/repos/#{owner}/#{repo}/pulls", { state: state })
      rescue => e
        Rails.logger.error "GitHub API Error: #{e.message}"
        []
      end

      def issues(owner, repo, state: 'open')
        get("/repos/#{owner}/#{repo}/issues", { state: state })
      rescue => e
        Rails.logger.error "GitHub API Error: #{e.message}"
        []
      end

      def workflows(owner, repo)
        get("/repos/#{owner}/#{repo}/actions/workflows")
      rescue => e
        Rails.logger.error "GitHub API Error: #{e.message}"
        []
      end

      def test_connection
        get('/user')
        { success: true, message: 'Verbindung erfolgreich' }
      rescue => e
        { success: false, message: e.message }
      end

      private

      def get(path, params = {})
        uri = URI("#{@base_url}#{path}")
        uri.query = URI.encode_www_form(params) unless params.empty?

        http = Net::HTTP.new(uri.host, uri.port)
        http.use_ssl = true

        request = Net::HTTP::Get.new(uri)
        request['Authorization'] = "token #{@token}"
        request['Accept'] = 'application/vnd.github.v3+json'
        request['User-Agent'] = 'Redmine DevOps Plugin'

        response = http.request(request)
        
        if response.code == '200'
          JSON.parse(response.body)
        else
          raise "GitHub API Error: #{response.code} - #{response.body}"
        end
      end
    end
  end
end

