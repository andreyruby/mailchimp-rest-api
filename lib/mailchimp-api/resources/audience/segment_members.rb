# frozen_string_literal: true

module MailchimpAPI
  module Audience
    # Provides methods for interacting with Mailchimp segment members
    # Segment members are subscribers who belong to a specific segment
    class SegmentMembers < Resource
      # Module with endpoints for SegmentMembers APIs
      module APIs
        include MailchimpAPI::Utils::IDValidation
        include Pagination::ListEachItemHelper
        include MailchimpAPI::Audience::Utils

        # List members in a specific segment
        # @param list_id [String] The ID of the Mailchimp list
        # @param segment_id [Integer, String] The ID of the segment
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing segment members
        # @example Get members in a segment
        #   segment_members.list('4ca5becb8d', 42)
        def list(list_id, segment_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{hex_id(list_id)}/segments/#{numeric_id(segment_id)}/members"
          client.get(path, query: query, body: body, headers: headers)
        end

        # Add a member to a static segment
        # @param list_id [String] The ID of the Mailchimp list
        # @param segment_id [Integer, String] The ID of the segment
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Member details
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing the added member
        # @example Add a member to a segment
        #   segment_members.create('4ca5becb8d', 42, body: {
        #     email_address: 'new@example.com'
        #   })
        def create(list_id, segment_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{hex_id(list_id)}/segments/#{numeric_id(segment_id)}/members"
          client.post(path, query: query, body: body, headers: headers)
        end

        # Remove a member from a static segment
        # @param list_id [String] The ID of the Mailchimp list
        # @param segment_id [Integer, String] The ID of the segment
        # @param email [String] The email address of the member to remove
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response
        # @example Remove a member from a segment
        #   segment_members.delete('4ca5becb8d', 42, 'user@example.com')
        def delete(list_id, segment_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{hex_id(list_id)}/segments/#{numeric_id(segment_id)}/members/#{subscriber_hash(email)}"
          client.delete(path, query: query, body: body, headers: headers)
        end

        # Iterate through all members in a segment
        # @param list_id [String] The ID of the Mailchimp list
        # @param segment_id [Integer, String] The ID of the segment
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @yield [Hash] Each segment member
        # @example Iterate through segment members
        #   segment_members.each('4ca5becb8d', 42) do |member|
        #     puts member[:email_address]
        #   end
        def each(list_id, segment_id, query: nil, body: nil, headers: nil, &block)
          list_each_item(:members, list_id, segment_id, query: query, body: body, headers: headers, &block)
        end
      end

      include APIs
      extend APIs
    end
  end
end
