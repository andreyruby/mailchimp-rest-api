# frozen_string_literal: true

require "net/http"

module MailchimpAPI
  #
  # Builds MailchimpAPI::FailedRequest error
  #
  class FailedRequestErrorBuilder
    # Matchings for Net::HTTP response class to MailchimpAPI::Error class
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
      # Builds FailedRequestError instance
      #
      # @param request [Request] Original request
      # @param response [Response] Original response
      #
      # @return [Errors::FailedRequestError] error object
      #
      def call(request:, response:)
        http_response = response.http_response
        error_message = "#{http_response.code} #{http_response.message}"
        error_class = find_error_class(http_response)

        error_class.new(error_message, response: response, request: request)
      end

      private

      def find_error_class(http_response)
        found_class = RESPONSE_ERROR_MAP.keys.find { |http_error_class| http_response.is_a?(http_error_class) }
        found_class ? RESPONSE_ERROR_MAP[found_class] : Errors::FailedRequest
      end
    end
  end
end
