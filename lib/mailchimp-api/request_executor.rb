# frozen_string_literal: true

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

    # @return [Integer, nil] Bytes of a non-JSON error body to add to error messages
    attr_reader :error_body_snippet_bytes

    # Creates a new request executor
    # @param request [Request] The request to execute
    # @param http_opts [Hash] HTTP client configuration options
    # @param retries [Hash] Retry configuration options
    # @param error_body_snippet_bytes [Integer, nil] Bytes of a non-JSON error body to add to error messages
    def initialize(request, http_opts: {}, retries: {}, error_body_snippet_bytes: nil)
      @request = request
      @http_opts = http_opts
      @retries = retries
      @error_body_snippet_bytes = error_body_snippet_bytes
    end

    # Executes the request with retry logic
    # @return [Response] The response from the API
    # @raise [Errors::FailedRequest] If the request fails and cannot be retried
    # @raise [Errors::NetworkError] If a network error occurs and cannot be retried
    def call
      response = execute_request
      if response.failed?
        raise FailedRequestErrorBuilder.call(
          request: request, response: response, error_body_snippet_bytes: error_body_snippet_bytes
        )
      end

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

      retry_request(retry_number)
    end

    def handle_failed_response(response, retry_number)
      will_retry = retries[:enabled] && retryable?(response, retry_number)
      will_retry ? retry_request(retry_number) : response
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

    def retry_request(current_retry_number)
      sleep_time = retry_sleep_seconds(current_retry_number)
      sleep(sleep_time) if sleep_time.positive?
      execute_request(retry_number: current_retry_number + 1)
    end

    def retries_limit_reached?(retry_number)
      retry_number >= retries[:count]
    end

    def retry_sleep_seconds(current_retry_number)
      seconds_per_retry = retries[:sleep]
      seconds_per_retry[current_retry_number] || seconds_per_retry.last || 1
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
