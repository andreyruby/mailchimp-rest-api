# frozen_string_literal: true

module MailchimpAPI
  # Namespace for methods related to pagination
  # @api private
  module Pagination
    # Internal module for handling pagination of list items
    # @api private
    module ListEachItemHelper
      private

      # Iterates through all items in a paginated list
      # @param items_field [Symbol] The field name containing the items in the response
      # @param args [Array] Arguments to pass to the list method
      # @param query [Hash] Query parameters
      # @param body [Hash] Request body
      # @param headers [Hash] Request headers
      # @yield [Hash] Each item from the list
      # @return [Enumerator] If no block given
      def list_each_item(items_field, *args, query: nil, body: nil, headers: nil, &block)
        return enum_for(:list_each_item, items_field, *args, query: query, body: body, headers: headers) unless block

        query = PrepareQueryParams.call(query, items_field: items_field)

        loop do
          response = list(*args, query: query, body: body, headers: headers)
          response.body.fetch(items_field).each(&block)

          total_received_items_count = query.fetch(:offset) + query.fetch(:count)
          break if total_received_items_count >= response.body.fetch(:total_items)

          query[:offset] = total_received_items_count
        end
      end
    end
  end
end
