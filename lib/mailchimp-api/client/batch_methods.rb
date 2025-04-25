# frozen_string_literal: true

module MailchimpAPI
  class Client
    #
    # Methods to create and run batch requests
    #
    module BatchMethods
      def batch_get_request(path, query: nil, body: nil, headers: nil, operation_id: nil)
        new_batch_request(Net::HTTP::Get, path, query: query, body: body, headers: headers, operation_id: operation_id)
      end

      def batch_post_request(path, query: nil, body: nil, headers: nil, operation_id: nil)
        new_batch_request(Net::HTTP::Post, path, query: query, body: body, headers: headers, operation_id: operation_id)
      end

      def batch_put_request(path, query: nil, body: nil, headers: nil, operation_id: nil)
        new_batch_request(Net::HTTP::Put, path, query: query, body: body, headers: headers, operation_id: operation_id)
      end

      def batch_patch_request(path, query: nil, body: nil, headers: nil, operation_id: nil)
        new_batch_request(Net::HTTP::Patch, path, query: query, body: body, headers: headers, operation_id: operation_id)
      end

      def batch_delete_request(path, query: nil, body: nil, headers: nil, operation_id: nil)
        new_batch_request(Net::HTTP::Delete, path, query: query, body: body, headers: headers, operation_id: operation_id)
      end

      def batch(batch_requests, query: nil)
        operations = batch_requests.map(&:operation)
        post("batches", query: query, body: {operations: operations})
      end

      private

      # rubocop:disable Metrics/ParameterLists
      def new_batch_request(http_method, path, query: nil, body: nil, headers: nil, operation_id: nil)
        request = new_request(http_method, path: path, query: query, body: body, headers: headers)
        BatchRequest.new(request, operation_id: operation_id)
      end
      # rubocop:enable Metrics/ParameterLists
    end
  end
end
