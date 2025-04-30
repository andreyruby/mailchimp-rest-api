# frozen_string_literal: true

module MailchimpAPI
  module Pagination
    # Internal class for preparing query parameters for paginated requests
    # @api private
    class PrepareQueryParams
      class << self
        # Prepares query parameters for paginated requests
        # @param query [Hash] Original query parameters
        # @param items_field [Symbol] Field name containing the items
        # @return [Hash] Prepared query parameters
        def call(query, items_field:)
          query ||= {}
          query = query.transform_keys(&:to_sym)

          prepare_offset(query)
          prepare_count(query)

          ensure_fields_included(query, items_field: items_field.to_s, total_field: "total_items")
          ensure_fields_not_excluded(query, items_field: items_field.to_s, total_field: "total_items")
          query
        end

        private

        def prepare_offset(query)
          query[:offset] = query[:offset].to_i
        end

        def prepare_count(query)
          query[:count] = query[:count].to_i
          query[:count] = 1000 if query[:count] == 0
        end

        def ensure_fields_included(query, items_field:, total_field:)
          fields = query[:fields] || ""
          fields_list = fields.split(",")

          has_items_field = fields_list.any? { |field| field.start_with?("#{items_field}.") }
          has_total_field = fields_list.include?(total_field)

          fields_list.push(items_field) unless has_items_field
          fields_list.push(total_field) unless has_total_field
          query[:fields] = fields_list.uniq.join(",")
        end

        def ensure_fields_not_excluded(query, items_field:, total_field:)
          excluded_fields = query[:excluded_fields]
          return unless excluded_fields

          excluded_fields = (excluded_fields.split(",") - [items_field.to_s, total_field]).join(",")
          excluded_fields.empty? ? query.delete(:excluded_fields) : query[:excluded_fields] = excluded_fields
        end
      end
    end
  end
end
