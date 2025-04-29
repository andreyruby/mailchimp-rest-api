# frozen_string_literal: true

module MailchimpAPI
  class Client
    # Methods to create and run batch requests
    module BatchMethods
      # Creates a new batch GET request
      # @param path [String] API endpoint path
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional request body
      # @param headers [Hash] Optional request headers
      # @param operation_id [String] Optional operation ID
      # @return [BatchRequest] New batch request
      # @example
      #   request = client.batch_get_request("/lists", operation_id: "get_lists")
      def batch_get_request(path, query: nil, body: nil, headers: nil, operation_id: nil)
        new_batch_request(Net::HTTP::Get, path, query: query, body: body, headers: headers, operation_id: operation_id)
      end

      # Creates a new batch POST request
      # @param path [String] API endpoint path
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional request body
      # @param headers [Hash] Optional request headers
      # @param operation_id [String] Optional operation ID
      # @return [BatchRequest] New batch request
      # @example
      #   request = client.batch_post_request("/lists", body: { name: "New List" }, operation_id: "create_list")
      def batch_post_request(path, query: nil, body: nil, headers: nil, operation_id: nil)
        new_batch_request(Net::HTTP::Post, path, query: query, body: body, headers: headers, operation_id: operation_id)
      end

      # Creates a new batch PUT request
      # @param path [String] API endpoint path
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional request body
      # @param headers [Hash] Optional request headers
      # @param operation_id [String] Optional operation ID
      # @return [BatchRequest] New batch request
      # @example
      #   request = client.batch_put_request("/lists/123", body: { name: "Updated List" }, operation_id: "update_list")
      def batch_put_request(path, query: nil, body: nil, headers: nil, operation_id: nil)
        new_batch_request(Net::HTTP::Put, path, query: query, body: body, headers: headers, operation_id: operation_id)
      end

      # Creates a new batch PATCH request
      # @param path [String] API endpoint path
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional request body
      # @param headers [Hash] Optional request headers
      # @param operation_id [String] Optional operation ID
      # @return [BatchRequest] New batch request
      # @example
      #   request = client.batch_patch_request("/lists/123", body: { name: "Updated List" }, operation_id: "update_list")
      def batch_patch_request(path, query: nil, body: nil, headers: nil, operation_id: nil)
        new_batch_request(Net::HTTP::Patch, path, query: query, body: body, headers: headers, operation_id: operation_id)
      end

      # Creates a new batch DELETE request
      # @param path [String] API endpoint path
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional request body
      # @param headers [Hash] Optional request headers
      # @param operation_id [String] Optional operation ID
      # @return [BatchRequest] New batch request
      # @example
      #   request = client.batch_delete_request("/lists/123", operation_id: "delete_list")
      def batch_delete_request(path, query: nil, body: nil, headers: nil, operation_id: nil)
        new_batch_request(Net::HTTP::Delete, path, query: query, body: body, headers: headers, operation_id: operation_id)
      end

      # Executes a batch of requests
      # @param batch_requests [Array<BatchRequest>] Array of batch requests to execute
      # @param query [Hash] Optional query parameters
      # @return [Response] API response
      # @example
      #   requests = [
      #     client.batch_get_request("/lists", operation_id: "get_lists"),
      #     client.batch_post_request("/lists", body: { name: "New List" }, operation_id: "create_list")
      #   ]
      #   response = client.batch(requests)
      def batch(batch_requests, query: nil)
        operations = batch_requests.map(&:operation)
        post("batches", query: query, body: {operations: operations})
      end

      private

      # Creates a new batch request
      # @param http_method [Net::HTTP::Request] HTTP method class
      # @param path [String] API endpoint path
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional request body
      # @param headers [Hash] Optional request headers
      # @param operation_id [String] Optional operation ID
      # @return [BatchRequest] New batch request
      def new_batch_request(http_method, path, query: nil, body: nil, headers: nil, operation_id: nil)
        request = new_request(http_method, path: path, query: query, body: body, headers: headers)
        BatchRequest.new(request, operation_id: operation_id)
      end
    end
  end
end
