# frozen_string_literal: true

require "time"

module MailchimpAPI
  # Internal class for executing HTTP requests with retry logic
  # @api private
  class RequestExecutor
    # @return [Request] The request to be executed
    attr_reader :request

    # @return [Hash] HTTP client configuration options
    attr_reader :http_opts

    # @return [Hash] Retry configuration options
    attr_reader :retries

    # Creates a new request executor
    # @param request [Request] The request to execute
    # @param http_opts [Hash] HTTP client configuration options
    # @param retries [Hash] Retry configuration options
    def initialize(request, http_opts: {}, retries: {})
      @request = request
      @http_opts = http_opts
      @retries = retries
    end

    # Executes the request with retry logic
    # @return [Response] The response from the API
    # @raise [Errors::FailedRequest] If the request fails and cannot be retried
    # @raise [Errors::NetworkError] If a network error occurs and cannot be retried
    def call
      response = execute_request
      raise FailedRequestErrorBuilder.call(request: request, response: response) if response.failed?

      response
    end

    private

    def execute_request(retry_number: 0)
      response = execute_net_http_request
    rescue => error
      unknown_network_error?(error) ? handle_unknown_error(error) : handle_network_error(error, retry_number)
    else
      response.success? ? response : handle_failed_response(response, retry_number)
    end

    def handle_network_error(error, retry_number)
      will_retry = retries[:enabled] && !retries_limit_reached?(retry_number)
      raise NetworkErrorBuilder.call(request: request, error: error) unless will_retry

      retry_request(retry_number, retry_sleep_seconds(retry_number))
    end

    def handle_failed_response(response, retry_number)
      return response unless retries[:enabled] && retryable?(response, retry_number)

      sleep_time = retry_sleep_seconds(retry_number, response)
      sleep_time ? retry_request(retry_number, sleep_time) : response
    end

    def execute_net_http_request
      uri = request.uri

      http_response =
        # response_body_encoding: body string gets the response charset (e.g. UTF-8)
        Net::HTTP.start(uri.hostname, uri.port, use_ssl: true, response_body_encoding: true, **http_opts) do |http|
          http.max_retries = 0 # we have custom retries logic
          http.request(request.http_request)
        end

      Response.new(http_response, request: request)
    end

    def retry_request(current_retry_number, sleep_time)
      sleep(sleep_time) if sleep_time.positive?
      execute_request(retry_number: current_retry_number + 1)
    end

    def retries_limit_reached?(retry_number)
      retry_number >= retries[:count]
    end

    # Seconds to sleep before the next retry, or nil to give up retrying.
    # Configured sleep, or the response's Retry-After when it is longer.
    # Retry-After is honoured only when retries[:max_retry_after] is set; when
    # it asks to wait longer than that, retrying earlier is pointless, so we
    # give up.
    def retry_sleep_seconds(current_retry_number, response = nil)
      seconds_per_retry = retries[:sleep]
      configured = seconds_per_retry[current_retry_number] || seconds_per_retry.last || 1

      max_retry_after = retries[:max_retry_after]
      retry_after = max_retry_after && response && retry_after_seconds(response)
      return configured unless retry_after
      return if retry_after > max_retry_after

      [configured, retry_after].max # never shorter than configured sleep
    end

    # Parses Retry-After header: delay in seconds or HTTP date (RFC 9110, section 10.2.3)
    def retry_after_seconds(response)
      value = response.http_headers["retry-after"]&.strip
      return if value.nil? || value.empty?
      return value.to_i if /\A\d+\z/.match?(value)

      [Time.httpdate(value) - Time.now, 0].max
    rescue ArgumentError
      nil
    end

    def retryable?(response, retry_number)
      response.failed? && response.retryable? && !retries_limit_reached?(retry_number)
    end

    def unknown_network_error?(error)
      NetworkErrorBuilder::ERRORS.none? { |network_error_class| error.is_a?(network_error_class) }
    end

    def handle_unknown_error(error)
      raise error
    end
  end
end
