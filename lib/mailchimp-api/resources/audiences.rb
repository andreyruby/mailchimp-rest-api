# frozen_string_literal: true

module MailchimpAPI
  # Provides methods for interacting with Mailchimp audiences
  # Audience allows to store and manage your contacts.
  class Audiences < Resource
    # Module with endpoints for Audiences APIs
    module APIs
      include MailchimpAPI::Utils::PathEscape
      include Pagination::ListEachItemHelper

      # List audiences
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional request body
      # @param headers [Hash] Optional request headers
      # @return [Response] API response containing audiences
      # @example Get audiences
      #   audiences.list
      def list(query: nil, body: nil, headers: nil)
        path = "/lists"
        client.get(path, query: query, body: body, headers: headers)
      end

      # Create a new audience
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Audience attributes
      # @param headers [Hash] Optional request headers
      # @return [Response] API response containing the created folder
      # @example Create a new folder
      #   audiences.create(body: {name: 'Product Updates'})
      def create(query: nil, body: nil, headers: nil)
        path = "/lists"
        client.post(path, query: query, body: body, headers: headers)
      end

      # Show details for a specific audience
      # @param list_id [String] The ID of the audience
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional request body
      # @param headers [Hash] Optional request headers
      # @return [Response] API response containing audience details
      # @example Get details for an audience
      #   audiences.show('audience789')
      def show(list_id, query: nil, body: nil, headers: nil)
        path = "/lists/#{path_escape(list_id)}"
        client.get(path, query: query, body: body, headers: headers)
      end

      # Delete an audience
      # @param list_id [String] The ID of the audience
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional request body
      # @param headers [Hash] Optional request headers
      # @return [Response] API response
      # @example Delete an audience
      #   audiences.delete('audience789')
      def delete(list_id, query: nil, body: nil, headers: nil)
        path = "/lists/#{path_escape(list_id)}"
        client.delete(path, query: query, body: body, headers: headers)
      end

      # Update an audience
      # @param list_id [String] The ID of the audience
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Updated audience attributes
      # @param headers [Hash] Optional request headers
      # @return [Response] API response containing updated audience
      # @example Update an audience name
      #   audiences.update('audience789', body: {
      #     name: 'Updated Audience Name'
      #   })
      def update(list_id, query: nil, body: nil, headers: nil)
        path = "/lists/#{path_escape(list_id)}"
        client.patch(path, query: query, body: body, headers: headers)
      end

      # Batch update members in audience
      # @param list_id [String] The ID of the audience
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Updated audience attributes
      # @param headers [Hash] Optional request headers
      # @return [Response] API response containing updated audience
      # @example Update existing members
      #   audiences.update('audience789', body: {
      #     members: members,
      #     update_existing: true
      #   })
      def batch_update_members(list_id, query: nil, body: nil, headers: nil)
        path = "/lists/#{path_escape(list_id)}"
        client.post(path, query: query, body: body, headers: headers)
      end

      # Iterate through all audiences
      # @param list_id [String] The ID of the audience
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional request body
      # @param headers [Hash] Optional request headers
      # @yield [Hash] Each audience
      # @example Iterate through all audiences
      #   audiences.each do |audience|
      #     puts audience[:name]
      #   end
      def each(query: nil, body: nil, headers: nil, &block)
        list_each_item(:lists, query: query, body: body, headers: headers, &block)
      end
    end

    include APIs
    extend APIs
  end
end
