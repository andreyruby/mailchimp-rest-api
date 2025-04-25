# frozen_string_literal: true

module MailchimpAPI
  class Client
    module PaginationMethods
      # rubocop:disable Metrics/AbcSize, Metrics/MethodLength
      def next_page(response)
        unless response.body.key?(:total_items)
          raise Error, "Please ensure `total_items` field is not excluded from response"
        end

        request = response.request
        query = request.query

        count = query.key?(:count) ? query[:count].to_i : 10
        offset = query.key?(:offset) ? query[:offset].to_i : 0

        body = response.body
        total_items = body[:total_items].to_i
        is_final_page = ((offset + count) >= total_items)
        return if is_final_page

        new_query = query.merge(offset: offset + count, count: count)

        get(
          request.path,
          query: new_query,
          body: request.body,
          headers: request.headers
        )
      end
      # rubocop:enable Metrics/AbcSize, Metrics/MethodLength

      def each_page(response, &block)
        return enum_for(:each_page, response) unless block

        page = response
        yield(page)
        yield(page) while (page = next_page(page))
      end

      def each_page_item(response, items_field_name, &block)
        return enum_for(:each_page_item, response, items_field_name) unless block

        each_page(response) do |page|
          page.body.fetch(items_field_name).each(&block)
        end
      end
    end
  end
end
