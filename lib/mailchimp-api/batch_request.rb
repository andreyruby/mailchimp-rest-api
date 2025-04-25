# frozen_string_literal: true

module MailchimpAPI
  class BatchRequest
    API_VERSION_PREFIX = "/#{MailchimpAPI::API_VERSION}"

    attr_reader :request, :operation_id

    def initialize(request, operation_id: nil)
      @request = request
      @operation_id = operation_id
    end

    # Make a batch operation request
    # https://mailchimp.com/developer/marketing/guides/run-async-requests-batch-endpoint/#make-a-batch-operations-request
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
