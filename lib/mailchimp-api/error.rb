# frozen_string_literal: true

module MailchimpAPI
  #
  # Common interface for all errors
  #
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

  #
  # Namespace for specific MailchimpAPI errors
  #
  module Errors
    #
    # Raised when Mailchimp responds with any status code except 200, 201, 202, 204
    #
    class FailedRequest < Error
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

    #
    # Raised when a network raised when executing the request
    # List of network errors can be found in errors/network_error_builder.rb
    #
    class NetworkError < Error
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

    # 400
    class BadRequest < FailedRequest
    end

    # 401
    class Unauthorized < FailedRequest
    end

    # 403
    class Forbidden < FailedRequest
    end

    # 404
    class NotFound < FailedRequest
    end

    # 405
    class MethodNotAllowed < FailedRequest
    end

    # 414
    class RequestURITooLong < FailedRequest
    end

    # 422
    class UnprocessableEntity < FailedRequest
    end

    # 426
    class UpgradeRequired < FailedRequest
    end

    # 429
    class TooManyRequests < FailedRequest
    end

    # 5xx
    class ServerError < FailedRequest
    end
  end
end
