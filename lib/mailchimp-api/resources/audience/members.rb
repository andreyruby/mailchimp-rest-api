# frozen_string_literal: true

module MailchimpAPI
  # Contains classes related to Audiences APIs collection
  module Audience
    # Provides methods for interacting with Mailchimp list members
    # Members are subscribers who belong to a Mailchimp list
    class Members < Resource
      # Module with endpoints for Members APIs
      module APIs
        include MailchimpAPI::Utils::PathEscape
        include Pagination::ListEachItemHelper
        include MailchimpAPI::Audience::Utils

        # List members in a specific list
        # @param list_id [String] The ID of the Mailchimp list
        # @param query [Hash] Optional query parameters
        # @option query [Integer] :count Number of records to return (default: 10)
        # @option query [Integer] :offset Number of records to skip (default: 0)
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing list members
        # @example Get first 10 members of a list
        #   members.list('list123')
        # @example Get members 11-20
        #   members.list('list123', query: { count: 10, offset: 10 })
        def list(list_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/members"
          client.get(path, query: query, body: body, headers: headers)
        end

        # Add a new member to a list
        # @param list_id [String] The ID of the Mailchimp list
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Member attributes
        # @option body [String] :email_address The member's email address
        # @option body [String] :status Subscription status (subscribed, unsubscribed, etc.)
        # @option body [Hash] :merge_fields Merge fields like FNAME, LNAME
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing the created member
        # @example Add a new subscriber
        #   members.create('list123', body: {
        #     email_address: 'new@example.com',
        #     status: 'subscribed',
        #     merge_fields: { FNAME: 'John', LNAME: 'Doe' }
        #   })
        def create(list_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/members"
          client.post(path, query: query, body: body, headers: headers)
        end

        # Show details for a specific member
        # @param list_id [String] The ID of the Mailchimp list
        # @param email [String] The member's email address
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing member details
        # @example Get member details
        #   members.show('list123', 'user@example.com')
        def show(list_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/members/#{subscriber_hash(email)}"
          client.get(path, query: query, body: body, headers: headers)
        end

        # Archive a list member (soft delete)
        # @param list_id [String] The ID of the Mailchimp list
        # @param email [String] The member's email address
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response
        # @example Archive a member
        #   members.archive('list123', 'user@example.com')
        def archive(list_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/members/#{subscriber_hash(email)}"
          client.delete(path, query: query, body: body, headers: headers)
        end

        # Update a list member
        # @param list_id [String] The ID of the Mailchimp list
        # @param email [String] The member's email address
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Updated member attributes
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing updated member
        # @example Update member status
        #   members.update('list123', 'user@example.com', body: {
        #     status: 'unsubscribed'
        #   })
        def update(list_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/members/#{subscriber_hash(email)}"
          client.patch(path, query: query, body: body, headers: headers)
        end

        # Add or update a list member
        # @param list_id [String] The ID of the Mailchimp list
        # @param email [String] The member's email address
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Member attributes
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing the member
        # @example Add or update a member
        #   members.add_or_update('list123', 'user@example.com', body: {
        #     status: 'subscribed',
        #     merge_fields: { FNAME: 'Updated Name' }
        #   })
        def add_or_update(list_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/members/#{subscriber_hash(email)}"
          client.put(path, query: query, body: body, headers: headers)
        end

        # Permanently delete a list member
        # @param list_id [String] The ID of the Mailchimp list
        # @param email [String] The member's email address
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response
        # @example Permanently delete a member
        #   members.delete_permanent('list123', 'user@example.com')
        def delete_permanent(list_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/members/#{subscriber_hash(email)}/actions/delete-permanent"
          client.post(path, query: query, body: body, headers: headers)
        end

        # Iterate through all members in a list
        # @param list_id [String] The ID of the Mailchimp list
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @yield [Hash] Each list member
        # @example Iterate through list members
        #   members.each('list123') do |member|
        #     puts member[:email_address]
        #   end
        def each(list_id, query: nil, body: nil, headers: nil, &block)
          list_each_item(:members, list_id, query: query, body: body, headers: headers, &block)
        end
      end

      include APIs
      extend APIs
    end
  end
end
