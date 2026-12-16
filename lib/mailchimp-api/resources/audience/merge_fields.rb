# frozen_string_literal: true

module MailchimpAPI
  module Audience
    # Provides methods for interacting with Mailchimp member fields
    # Allows to manage merge fields for an audience
    class MergeFields < Resource
      # Module with endpoints for MergeFields APIs
      module APIs
        include MailchimpAPI::Utils::IDValidation
        include Pagination::ListEachItemHelper

        # List merge fields for a specific list
        # @param list_id [String] The ID of the Mailchimp list
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing merge_fields
        # @example Get merge fields for a list
        #   merge_fields.list('4ca5becb8d')
        def list(list_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{hex_id(list_id)}/merge-fields"
          client.get(path, query: query, body: body, headers: headers)
        end

        # Create a new merge field
        # @param list_id [String] The ID of the Mailchimp list
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Merge field attributes
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing the created merge field
        # @example Create a static merge field
        #   merge_fields.create('4ca5becb8d', body: {
        #     name: 'Settings link',
        #     tag: 'SETTINGS'
        #     type: 'text',
        #     public: false
        #   })
        def create(list_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{hex_id(list_id)}/merge-fields"
          client.post(path, query: query, body: body, headers: headers)
        end

        # Show details for a specific merge field
        # @param list_id [String] The ID of the Mailchimp list
        # @param merge_id [Integer, String] The ID of the merge field
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing merge field details
        # @example Get details for a merge field
        #   merge_fields.show('4ca5becb8d', 3)
        def show(list_id, merge_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{hex_id(list_id)}/merge-fields/#{numeric_id(merge_id)}"
          client.get(path, query: query, body: body, headers: headers)
        end

        # Update a merge field
        # @param list_id [String] The ID of the Mailchimp list
        # @param merge_id [Integer, String] The ID of the merge field to update
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Updated merge field attributes
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing updated merge field
        # @example Update a merge field name
        #   merge_fields.update('4ca5becb8d', 3, body: {
        #     name: 'Updated Merge Field Name'
        #   })
        def update(list_id, merge_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{hex_id(list_id)}/merge-fields/#{numeric_id(merge_id)}"
          client.patch(path, query: query, body: body, headers: headers)
        end

        # Delete a merge field
        # @param list_id [String] The ID of the Mailchimp list
        # @param merge_id [Integer, String] The ID of the merge field to delete
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response
        # @example Delete a merge field
        #   merge_fields.delete('4ca5becb8d', 3)
        def delete(list_id, merge_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{hex_id(list_id)}/merge-fields/#{numeric_id(merge_id)}"
          client.delete(path, query: query, body: body, headers: headers)
        end

        # Iterate through all merge fields for a list
        # @param list_id [String] The ID of the Mailchimp list
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @yield [Hash] Each merge field
        # @example Iterate through merge fields
        #   merge_fields.each('4ca5becb8d') do |merge_field|
        #     puts merge_field[:name]
        #   end
        def each(list_id, query: nil, body: nil, headers: nil, &block)
          list_each_item(:merge_fields, list_id, query: query, body: body, headers: headers, &block)
        end
      end

      include APIs
      extend APIs
    end
  end
end
