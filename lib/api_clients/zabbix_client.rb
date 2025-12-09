module RedmineDevops
  module ApiClients
    class ZabbixClient
      attr_reader :username, :password, :base_url, :auth_token

      def initialize(username:, password:, base_url:)
        @username = username
        @password = password
        @base_url = base_url.chomp('/')
        @auth_token = nil
      end

      def authenticate
        response = api_request('user.login', {
          user: @username,
          password: @password
        })
        @auth_token = response['result']
        @auth_token
      rescue => e
        Rails.logger.error "Zabbix Authentication Error: #{e.message}"
        nil
      end

      def hosts(filter: {})
        authenticate unless @auth_token
        api_request('host.get', {
          output: ['hostid', 'host', 'name', 'status'],
          filter: filter
        })['result']
      rescue => e
        Rails.logger.error "Zabbix API Error: #{e.message}"
        []
      end

      def problems(hostids: [], limit: 50)
        authenticate unless @auth_token
        params = {
          output: 'extend',
          selectAcknowledges: 'extend',
          selectTags: 'extend',
          selectSuppressionData: 'extend',
          recent: true,
          sortfield: ['eventid'],
          sortorder: 'DESC',
          limit: limit
        }
        params[:hostids] = hostids unless hostids.empty?
        api_request('problem.get', params)['result']
      rescue => e
        Rails.logger.error "Zabbix API Error: #{e.message}"
        []
      end

      def host_groups
        authenticate unless @auth_token
        api_request('hostgroup.get', {
          output: ['groupid', 'name']
        })['result']
      rescue => e
        Rails.logger.error "Zabbix API Error: #{e.message}"
        []
      end

      def test_connection
        authenticate
        if @auth_token
          { success: true, message: 'Verbindung erfolgreich' }
        else
          { success: false, message: 'Authentifizierung fehlgeschlagen' }
        end
      rescue => e
        { success: false, message: e.message }
      end

      private

      def api_request(method, params = {})
        uri = URI("#{@base_url}/api_jsonrpc.php")

        http = Net::HTTP.new(uri.host, uri.port)
        http.use_ssl = uri.scheme == 'https'

        request = Net::HTTP::Post.new(uri)
        request['Content-Type'] = 'application/json'

        body = {
          jsonrpc: '2.0',
          method: method,
          params: params,
          id: rand(1000..9999)
        }
        body[:auth] = @auth_token if @auth_token && method != 'user.login'

        request.body = body.to_json

        response = http.request(request)
        
        if response.code == '200'
          result = JSON.parse(response.body)
          if result['error']
            raise "Zabbix API Error: #{result['error']['message']}"
          end
          result
        else
          raise "Zabbix HTTP Error: #{response.code} - #{response.body}"
        end
      end
    end
  end
end

