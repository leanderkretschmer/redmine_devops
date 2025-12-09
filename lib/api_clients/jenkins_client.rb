module RedmineDevops
  module ApiClients
    class JenkinsClient
      attr_reader :username, :api_token, :base_url

      def initialize(username:, api_token:, base_url:)
        @username = username
        @api_token = api_token
        @base_url = base_url.chomp('/')
      end

      def jobs
        data = get_json('/api/json')
        data['jobs'] || []
      rescue => e
        Rails.logger.error "Jenkins API Error: #{e.message}"
        []
      end

      def job(job_name)
        get_json("/job/#{URI.encode_www_form_component(job_name)}/api/json")
      rescue => e
        Rails.logger.error "Jenkins API Error: #{e.message}"
        nil
      end

      def failed_jobs
        jobs.select { |job| job['color']&.include?('red') || job['color']&.include?('yellow') }
      rescue => e
        Rails.logger.error "Jenkins API Error: #{e.message}"
        []
      end

      def build_info(job_name, build_number)
        get_json("/job/#{URI.encode_www_form_component(job_name)}/#{build_number}/api/json")
      rescue => e
        Rails.logger.error "Jenkins API Error: #{e.message}"
        nil
      end

      def last_builds(job_name, limit: 10)
        job_data = job(job_name)
        return [] unless job_data && job_data['builds']

        builds = job_data['builds'].first(limit).map do |build|
          build_info(job_name, build['number'])
        end.compact
      rescue => e
        Rails.logger.error "Jenkins API Error: #{e.message}"
        []
      end

      def test_connection
        get_json('/api/json')
        { success: true, message: 'Verbindung erfolgreich' }
      rescue => e
        { success: false, message: e.message }
      end

      private

      def get_json(path)
        uri = URI("#{@base_url}#{path}")

        http = Net::HTTP.new(uri.host, uri.port)
        http.use_ssl = uri.scheme == 'https'

        request = Net::HTTP::Get.new(uri)
        request.basic_auth(@username, @api_token)

        response = http.request(request)
        
        if response.code == '200'
          JSON.parse(response.body)
        else
          raise "Jenkins API Error: #{response.code} - #{response.body}"
        end
      end
    end
  end
end

