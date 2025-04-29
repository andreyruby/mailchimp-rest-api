# frozen_string_literal: true

module MailchimpAPI
  # Base error class for all Mailchimp API errors
  class Error < StandardError
    # @return [Response, nil] Returned response with non-200 status code
    attr_reader :response

    # @return [Request] Sent request
    attr_reader :request

    # @return [String, nil] Error type returned by Mailchimp
    attr_reader :error_type

    # @return [String] Error title returned by Mailchimp or response error class name
    attr_reader :error_title

    # @return [String] Error status returned by Mailchimp or response HTTP status
    attr_reader :error_status

    # @return [String, nil] Error description returned by Mailchimp
    attr_reader :error_detail

    # @return [String, nil] Error ID returned by Mailchimp
    attr_reader :error_instance

    # @return [Hash, nil] Fields specific errors returned by Mailchimp
    attr_reader :error_fields
  end

  # Namespace for specific Mailchimp API errors
  module Errors
    # Raised when Mailchimp responds with any status code except 200, 201, 202, 204
    class FailedRequest < Error
      # Initializes a new FailedRequest error
      # @param message [String, nil] Error message
      # @param request [Request] The request that failed
      # @param response [Response] The response received from Mailchimp
      # @example
      #   begin
      #     client.get("/lists/123")
      #   rescue MailchimpAPI::Errors::FailedRequest => e
      #     puts e.error_title # => "Resource Not Found"
      #     puts e.error_detail # => "The requested resource could not be found."
      #   end
      def initialize(message = nil, request:, response:)
        @request = request
        @response = response

        body = response.body
        data = body.is_a?(Hash) ? body : {}
        @error_type = data[:type]
        @error_title = data[:title] || response.http_response.class.name
        @error_detail = data[:detail]
        @error_status = data[:status] || response.http_status
        @error_fields = data[:errors]
        @error_instance = data[:instance]

        message += "\n  #{response.http_body}" unless data.empty?
        super(message)
      end
    end

    # Raised when a network error occurs while executing the request
    class NetworkError < Error
      # Initializes a new NetworkError
      # @param message [String, nil] Error message
      # @param request [Request] The request that failed
      # @param error [Exception] The original network error
      # @example
      #   begin
      #     client.get("/lists")
      #   rescue MailchimpAPI::Errors::NetworkError => e
      #     puts e.error_title # => "Net::OpenTimeout"
      #     puts e.error_detail # => "execution expired"
      #   end
      def initialize(message = nil, request:, error:)
        super(message)
        @request = request
        @response = nil

        @error_type = nil
        @error_title = error.class.name
        @error_detail = error.message
        @error_status = nil
        @error_fields = nil
        @error_instance = nil
      end
    end

    # Raised when Mailchimp returns a 400 Bad Request status code
    class BadRequest < FailedRequest
    end

    # Raised when Mailchimp returns a 401 Unauthorized status code
    class Unauthorized < FailedRequest
    end

    # Raised when Mailchimp returns a 403 Forbidden status code
    class Forbidden < FailedRequest
    end

    # Raised when Mailchimp returns a 404 Not Found status code
    class NotFound < FailedRequest
    end

    # Raised when Mailchimp returns a 405 Method Not Allowed status code
    class MethodNotAllowed < FailedRequest
    end

    # Raised when Mailchimp returns a 414 Request URI Too Long status code
    class RequestURITooLong < FailedRequest
    end

    # Raised when Mailchimp returns a 422 Unprocessable Entity status code
    class UnprocessableEntity < FailedRequest
    end

    # Raised when Mailchimp returns a 426 Upgrade Required status code
    class UpgradeRequired < FailedRequest
    end

    # Raised when Mailchimp returns a 429 Too Many Requests status code
    class TooManyRequests < FailedRequest
    end

    # Raised when Mailchimp returns a 5xx Server Error status code
    class ServerError < FailedRequest
    end
  end
end
