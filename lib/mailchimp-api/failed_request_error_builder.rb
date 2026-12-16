# frozen_string_literal: true

require "net/http"

module MailchimpAPI
  # Internal class for building failed request error instances
  # @api private
  class FailedRequestErrorBuilder
    # Maps HTTP response classes to corresponding Mailchimp API error classes
    # @return [Hash] Mapping of Net::HTTP response classes to MailchimpAPI::Error classes
    RESPONSE_ERROR_MAP = {
      Net::HTTPBadRequest => Errors::BadRequest,                     # 400
      Net::HTTPUnauthorized => Errors::Unauthorized,                 # 401
      Net::HTTPForbidden => Errors::Forbidden,                       # 403
      Net::HTTPNotFound => Errors::NotFound,                         # 404
      Net::HTTPMethodNotAllowed => Errors::MethodNotAllowed,         # 405
      Net::HTTPRequestURITooLong => Errors::RequestURITooLong,       # 414
      Net::HTTPUnprocessableEntity => Errors::UnprocessableEntity,   # 422
      Net::HTTPUpgradeRequired => Errors::UpgradeRequired,           # 426
      Net::HTTPTooManyRequests => Errors::TooManyRequests,           # 429
      Net::HTTPServerError => Errors::ServerError                    # 5xx
    }.freeze

    class << self
      # Creates a new error instance based on the HTTP response
      # @param request [Request] The original request that failed
      # @param response [Response] The response containing the error
      # @param error_body_snippet_bytes [Integer, nil] Bytes of a non-JSON body to add to the message
      # @return [Errors::FailedRequest] Appropriate error instance
      def call(request:, response:, error_body_snippet_bytes: nil)
        http_response = response.http_response
        error_message = "#{http_response.code} #{http_response.message}"
        error_class = find_error_class(http_response)

        error_class.new(error_message, response: response, request: request, body_snippet_bytes: error_body_snippet_bytes)
      end

      private

      # Determines the appropriate error class based on the HTTP response
      # @param http_response [Net::HTTPResponse] The HTTP response
      # @return [Class] The appropriate MailchimpAPI::Error class
      def find_error_class(http_response)
        found_class = RESPONSE_ERROR_MAP.keys.find { |http_error_class| http_response.is_a?(http_error_class) }
        found_class ? RESPONSE_ERROR_MAP[found_class] : Errors::FailedRequest
      end
    end
  end
end
