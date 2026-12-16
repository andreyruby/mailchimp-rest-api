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
      # @param body_snippet_bytes [Integer, nil] When the body is not a JSON object, add up to
      #   this many bytes of it to the message (nil: don't)
      # @example
      #   begin
      #     client.get("/lists/123")
      #   rescue MailchimpAPI::Errors::FailedRequest => e
      #     puts e.error_title # => "Resource Not Found"
      #     puts e.error_detail # => "The requested resource could not be found."
      #   end
      def initialize(message = nil, request:, response:, body_snippet_bytes: nil)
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

        details = response_details(response, data, body_snippet_bytes)
        message = "#{message}#{details}" if details
        super(message)
      end

      private

      # Response body for the error message: the body as is when it is a JSON
      # object. Otherwise, when body_snippet_bytes is set, content type/encoding
      # and an inspected, truncated snippet, so that unexpected bodies (HTML,
      # compressed bytes) are visible.
      def response_details(response, data, body_snippet_bytes)
        return "\n  #{response.http_body}" unless data.empty?
        return unless body_snippet_bytes&.positive?

        body = response.http_body
        return if !body.is_a?(String) || body.empty?

        snippet = body.byteslice(0, body_snippet_bytes).inspect
        snippet += "..." if body.bytesize > body_snippet_bytes
        "\n  #{content_description(response.http_headers)}#{snippet}"
      end

      def content_description(headers)
        parts = %w[content-type content-encoding].filter_map { |name| "#{name}: #{headers[name]}" if headers[name] }
        parts.empty? ? "" : "(#{parts.join(", ")}) "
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
