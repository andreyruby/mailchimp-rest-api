# frozen_string_literal: true

module MailchimpAPI
  module Audience
    # Provides methods for interacting with Mailchimp member tags
    # Tags help organize and segment your subscribers
    class MemberTags < Resource
      # Module with endpoints for MemberTags APIs
      module APIs
        include MailchimpAPI::Utils::IDValidation
        include Pagination::ListEachItemHelper
        include MailchimpAPI::Audience::Utils

        # List tags for a specific member
        # @param list_id [String] The ID of the Mailchimp list
        # @param email [String] The member's email address
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing member tags
        # @example Get tags for a member
        #   member_tags.list('4ca5becb8d', 'user@example.com')
        def list(list_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{hex_id(list_id)}/members/#{subscriber_hash(email)}/tags"
          client.get(path, query: query, body: body, headers: headers)
        end

        # Add or update tags for a member
        # @param list_id [String] The ID of the Mailchimp list
        # @param email [String] The member's email address
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Tags to add/update
        # @option body [Array<Hash>] :tags Array of tag objects
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing update status
        # @example Add tags to a member
        #   member_tags.create('4ca5becb8d', 'user@example.com', body: {
        #     tags: [
        #       { name: 'Customer', status: 'active' },
        #       { name: 'VIP', status: 'active' }
        #     ]
        #   })
        def create(list_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{hex_id(list_id)}/members/#{subscriber_hash(email)}/tags"
          client.post(path, query: query, body: body, headers: headers)
        end

        # Iterate through all tags for a member
        # @param list_id [String] The ID of the Mailchimp list
        # @param email [String] The member's email address
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @yield [Hash] Each member tag
        # @example Iterate through member tags
        #   member_tags.each('4ca5becb8d', 'user@example.com') do |tag|
        #     puts tag[:name]
        #   end
        def each(list_id, email, query: nil, body: nil, headers: nil, &block)
          list_each_item(:tags, list_id, email, query: query, body: body, headers: headers, &block)
        end
      end

      include APIs
      extend APIs
    end
  end
end
