# frozen_string_literal: true

module MailchimpAPI
  # Internal class for building network error instances
  # @api private
  class NetworkErrorBuilder
    # List of network-related error classes that should be wrapped in NetworkError
    # @return [Array<Class>] Array of error classes that indicate network issues
    ERRORS = [
      IOError,
      Errno::ECONNABORTED,
      Errno::ECONNREFUSED,
      Errno::ECONNRESET,
      Errno::EHOSTUNREACH,
      Errno::EPIPE,
      Errno::ETIMEDOUT,
      OpenSSL::SSL::SSLError,
      SocketError,
      Timeout::Error # Net::OpenTimeout, Net::ReadTimeout
    ].freeze

    class << self
      # Creates a new network error instance
      # @param request [Request] The original request that failed
      # @param error [StandardError] The original network error
      # @return [Errors::NetworkError] Wrapped network error instance
      def call(request:, error:)
        Errors::NetworkError.new(error.message, request: request, error: error)
      end
    end
  end
end
