#!/usr/bin/env ruby

require_relative 'check-http'
require 'json'

class CheckIntegrationBridge < CheckHttp

  def run
    super.run
  end

  #
  # parse the ib result
  #
  def parse_ib_result result
    check_result = 0
    result_string = ""
    parsed_result = JSON.parse result

    protocol = config[:ssl] ? 'https' : 'http'
    port = config[:port] ? ":#{config[:port]}" : ''
    baseIntegration = "#{protocol}://#{config[:host]}#{port}/apps/"

    #check the applications
    applications = parsed_result['applications']
    applications.each do |application|
      state = application['status']
        if state !~ /ACTIVE/
          result_string += result_string.empty? ? "" : ", "
          result_string += "APP: #{application['name']}: #{state}"
          check_result = 1
        end

        configurator = application['configurator']

        if configurator != nil && !configurator.empty?
          
          #check load URL
          controllerPath = configurator['loadUrl']
          if controllerPath != nil && !controllerPath.empty?
            uri = URI("#{baseIntegration}#{application['name']}#{controllerPath}")

            res = Net::HTTP.get_response(uri)
            if res.code != '200'
              result_string += result_string.empty? ? "" : ", "
              result_string += "APP #{application['name']} and Load URL: #{uri}"
              check_result = 2
            end
          end

          #check icon URL
          iconPath = configurator['iconUrl']
          if iconPath != nil && !iconPath.empty?
            uri = URI("#{baseIntegration}#{application['name']}#{iconPath}")

            res = Net::HTTP.get_response(uri)
            if res.code != '200'
              result_string += result_string.empty? ? "" : ", "
              result_string += "APP #{application['name']} and Icon URL: #{uri}"
              check_result = 3
            end
          end
        end
    end

    # check the underlying serivces
    services = parsed_result['services']
    services.each do |service, service_detail|
      state = service_detail['connectivity']
      if state !~ /UP/
        result_string += result_string.empty? ? "" : ", "
        result_string += "SERV: #{service}: #{state}"
        check_result = 4
      end
    end

    # check the overall status
    status =  parsed_result['status']
    check_result = 4 unless status == "UP"

    return check_result, result_string
  end

  def handle_response(res, size, body)
    case res.code
      when /^2/
        result, result_detail = parse_ib_result res.body
        case result
          when 0
            ok("#{res.code}, OK") unless config[:response_code]
          when 1
            warning("#{res.code}, #{result_detail}") unless config[:response_code]
          when 2
            warning("#{res.code}, #{result_detail}") unless config[:response_code]
          when 3
            warning("#{res.code}, #{result_detail}") unless config[:response_code]
          when 4
            warning("#{res.code}, #{result_detail}") unless config[:response_code]            
        end
      when /^4/, /^5/
        warning("#{res.code}, #{result_detail}") unless config[:response_code]
    end
    super.handle_response(res, size, body)
  end
end