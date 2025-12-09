module RedmineDevops
  module ApiClients
    class UptimeKumaClient
      attr_reader :api_token, :base_url

      def initialize(api_token:, base_url:)
        @api_token = api_token
        @base_url = base_url.chomp('/')
      end

      def monitors
        get('/api/monitors')
      rescue => e
        Rails.logger.error "UptimeKuma API Error: #{e.message}"
        []
      end

      def monitor(monitor_id)
        get("/api/monitors/#{monitor_id}")
      rescue => e
        Rails.logger.error "UptimeKuma API Error: #{e.message}"
        nil
      end

      def status_pages
        get('/api/status-pages')
      rescue => e
        Rails.logger.error "UptimeKuma API Error: #{e.message}"
        []
      end

      def heartbeat(monitor_id, limit: 100)
        get("/api/monitors/#{monitor_id}/heartbeats", { limit: limit })
      rescue => e
        Rails.logger.error "UptimeKuma API Error: #{e.message}"
        []
      end

      def status_summary
        monitors_data = monitors
        {
          total: monitors_data.length,
          up: monitors_data.count { |m| m['status'] == 'up' },
          down: monitors_data.count { |m| m['status'] == 'down' },
          pending: monitors_data.count { |m| m['status'] == 'pending' },
          maintenance: monitors_data.count { |m| m['maintenance'] == true }
        }
      rescue => e
        Rails.logger.error "UptimeKuma API Error: #{e.message}"
        { total: 0, up: 0, down: 0, pending: 0, maintenance: 0 }
      end

      def test_connection
        monitors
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
        request['Authorization'] = "Bearer #{@api_token}" if @api_token.present?
        request['Content-Type'] = 'application/json'

        response = http.request(request)
        
        case response.code
        when '200'
          JSON.parse(response.body)
        when '401'
          raise 'UptimeKuma API: Authentifizierung fehlgeschlagen'
        when '404'
          raise 'UptimeKuma API: Endpunkt nicht gefunden'
        else
          raise "UptimeKuma API Error: #{response.code} - #{response.body}"
        end
      end
    end
  end
end

