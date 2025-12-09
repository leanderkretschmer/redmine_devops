module RedmineDevops
  module ApiClients
    class GitLabClient
      attr_reader :token, :base_url

      def initialize(token:, base_url:)
        @token = token
        @base_url = base_url.chomp('/')
      end

      def projects
        get('/api/v4/projects', { membership: true })
      rescue => e
        Rails.logger.error "GitLab API Error: #{e.message}"
        []
      end

      def project(project_id)
        get("/api/v4/projects/#{project_id}")
      rescue => e
        Rails.logger.error "GitLab API Error: #{e.message}"
        nil
      end

      def commits(project_id, branch: 'main', per_page: 10)
        get("/api/v4/projects/#{project_id}/repository/commits", {
          ref_name: branch,
          per_page: per_page
        })
      rescue => e
        Rails.logger.error "GitLab API Error: #{e.message}"
        []
      end

      def merge_requests(project_id, state: 'opened')
        get("/api/v4/projects/#{project_id}/merge_requests", { state: state })
      rescue => e
        Rails.logger.error "GitLab API Error: #{e.message}"
        []
      end

      def pipelines(project_id, status: nil)
        params = {}
        params[:status] = status if status
        get("/api/v4/projects/#{project_id}/pipelines", params)
      rescue => e
        Rails.logger.error "GitLab API Error: #{e.message}"
        []
      end

      def issues(project_id, state: 'opened')
        get("/api/v4/projects/#{project_id}/issues", { state: state })
      rescue => e
        Rails.logger.error "GitLab API Error: #{e.message}"
        []
      end

      def test_connection
        get('/api/v4/user')
        { success: true, message: 'Verbindung erfolgreich' }
      rescue => e
        { success: false, message: e.message }
      end

      private

      def get(path, params = {})
        uri = URI("#{@base_url}#{path}")
        uri.query = URI.encode_www_form(params) unless params.empty?

        http = Net::HTTP.new(uri.host, uri.port)
        http.use_ssl = uri.scheme == 'https'

        request = Net::HTTP::Get.new(uri)
        request['PRIVATE-TOKEN'] = @token

        response = http.request(request)
        
        if response.code == '200'
          JSON.parse(response.body)
        else
          raise "GitLab API Error: #{response.code} - #{response.body}"
        end
      end
    end
  end
end

