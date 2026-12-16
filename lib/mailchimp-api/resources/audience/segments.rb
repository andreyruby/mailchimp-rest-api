# frozen_string_literal: true

module MailchimpAPI
  module Audience
    # Provides methods for interacting with Mailchimp segments
    # Segments allow you to group subscribers based on specific conditions
    class Segments < Resource
      # Module with endpoints for Segments APIs
      module APIs
        include MailchimpAPI::Utils::PathEscape
        include Pagination::ListEachItemHelper

        # List segments for a specific list
        # @param list_id [String] The ID of the Mailchimp list
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing segments
        # @example Get segments for a list
        #   segments.list('list123')
        def list(list_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/segments"
          client.get(path, query: query, body: body, headers: headers)
        end

        # Create a new segment
        # @param list_id [String] The ID of the Mailchimp list
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Segment attributes
        # @option body [String] :name The name of the segment
        # @option body [Array<Hash>] :conditions Segment conditions
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing the created segment
        # @example Create a static segment
        #   segments.create('list123', body: {
        #     name: 'Premium Customers',
        #     static_segment: ['user1@example.com', 'user2@example.com']
        #   })
        def create(list_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/segments"
          client.post(path, query: query, body: body, headers: headers)
        end

        # Show details for a specific segment
        # @param list_id [String] The ID of the Mailchimp list
        # @param segment_id [String] The ID of the segment
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing segment details
        # @example Get details for a segment
        #   segments.show('list123', 'segment456')
        def show(list_id, segment_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/segments/#{path_escape(segment_id)}"
          client.get(path, query: query, body: body, headers: headers)
        end

        # Update a segment
        # @param list_id [String] The ID of the Mailchimp list
        # @param segment_id [String] The ID of the segment to update
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Updated segment attributes
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing updated segment
        # @example Update a segment name
        #   segments.update('list123', 'segment456', body: {
        #     name: 'Updated Segment Name'
        #   })
        def update(list_id, segment_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/segments/#{path_escape(segment_id)}"
          client.patch(path, query: query, body: body, headers: headers)
        end

        # Delete a segment
        # @param list_id [String] The ID of the Mailchimp list
        # @param segment_id [String] The ID of the segment to delete
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response
        # @example Delete a segment
        #   segments.delete('list123', 'segment456')
        def delete(list_id, segment_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/segments/#{path_escape(segment_id)}"
          client.delete(path, query: query, body: body, headers: headers)
        end

        # Batch add or remove members from a static segment
        # @param list_id [String] The ID of the Mailchimp list
        # @param segment_id [String] The ID of the segment
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Members to add/remove
        # @option body [Array<String>] :members_to_add Array of emails to add
        # @option body [Array<String>] :members_to_remove Array of emails to remove
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing update status
        # @example Add and remove members from a segment
        #   segments.batch_add_or_remove_members('list123', 'segment456', body: {
        #     members_to_add: ['new@example.com'],
        #     members_to_remove: ['old@example.com']
        #   })
        def batch_add_or_remove_members(list_id, segment_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/segments/#{path_escape(segment_id)}"
          client.post(path, query: query, body: body, headers: headers)
        end

        # Iterate through all segments for a list
        # @param list_id [String] The ID of the Mailchimp list
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @yield [Hash] Each segment
        # @example Iterate through segments
        #   segments.each('list123') do |segment|
        #     puts segment[:name]
        #   end
        def each(list_id, query: nil, body: nil, headers: nil, &block)
          list_each_item(:segments, list_id, query: query, body: body, headers: headers, &block)
        end
      end

      include APIs
      extend APIs
    end
  end
end
