# frozen_string_literal: true

module MailchimpAPI
  # Internal class for constructing batch operation requests
  # @api private
  class BatchRequest
    # API version prefix to be removed from paths
    API_VERSION_PREFIX = "/#{MailchimpAPI::API_VERSION}"

    # @return [MailchimpAPI::Request] The original request object
    attr_reader :request

    # @return [String, nil] Optional operation ID for tracking batch operations
    attr_reader :operation_id

    # Creates a new batch request
    # @param request [MailchimpAPI::Request] The original request to be batched
    # @param operation_id [String, nil] Optional operation ID for tracking
    def initialize(request, operation_id: nil)
      @request = request
      @operation_id = operation_id
    end

    # Converts the request into a batch operation format
    # @return [Hash] The operation in format suitable for `/batch` request
    # @example
    #   {
    #     method: "GET",
    #     path: "/lists",
    #     params: { count: 10 },
    #     operation_id: "get_lists"
    #   }
    def operation
      operation = {
        method: request.method, # "GET", "POST", "PUT", "PATCH", "DELETE"
        path: request.path.delete_prefix(API_VERSION_PREFIX) # Path relative to version prefix
      }

      body = request.body
      operation[:body] = body if body

      params = request.query
      operation[:params] = params unless params.empty?

      operation[:operation_id] = operation_id if operation_id
      operation
    end
  end
end
