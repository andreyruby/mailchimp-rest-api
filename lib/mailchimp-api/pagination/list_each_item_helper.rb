# frozen_string_literal: true

module MailchimpAPI
  module Pagination
    module ListEachItemHelper
      private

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
