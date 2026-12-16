# frozen_string_literal: true

module MailchimpAPI
  module Audience
    # Provides methods for interacting with Mailchimp webhooks
    # Webhooks allow you to receive notifications about events in your Mailchimp account
    class Webhooks < Resource
      # Module with endpoints for Webhooks APIs
      module APIs
        include MailchimpAPI::Utils::PathEscape
        include Pagination::ListEachItemHelper

        # List webhooks for a specific list
        # @param list_id [String] The ID of the Mailchimp list
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing webhooks
        # @example Get webhooks for a list
        #   webhooks.list('list123')
        def list(list_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/webhooks"
          client.get(path, query: query, body: body, headers: headers)
        end

        # Create a new webhook
        # @param list_id [String] The ID of the Mailchimp list
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Webhook attributes
        # @option body [String] :url The URL for the webhook
        # @option body [Hash] :events Events to subscribe to
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing the created webhook
        # @example Create a webhook for subscribe events
        #   webhooks.create('list123', body: {
        #     url: 'https://example.com/webhook',
        #     events: { subscribe: true }
        #   })
        def create(list_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/webhooks"
          client.post(path, query: query, body: body, headers: headers)
        end

        # Show details for a specific webhook
        # @param list_id [String] The ID of the Mailchimp list
        # @param webhook_id [String] The ID of the webhook
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing webhook details
        # @example Get details for a webhook
        #   webhooks.show('list123', 'webhook456')
        def show(list_id, webhook_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/webhooks/#{path_escape(webhook_id)}"
          client.get(path, query: query, body: body, headers: headers)
        end

        # Delete a webhook
        # @param list_id [String] The ID of the Mailchimp list
        # @param webhook_id [String] The ID of the webhook to delete
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response
        # @example Delete a webhook
        #   webhooks.delete('list123', 'webhook456')
        def delete(list_id, webhook_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/webhooks/#{path_escape(webhook_id)}"
          client.delete(path, query: query, body: body, headers: headers)
        end

        # Update a webhook
        # @param list_id [String] The ID of the Mailchimp list
        # @param webhook_id [String] The ID of the webhook to update
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Updated webhook attributes
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing updated webhook
        # @example Update webhook events
        #   webhooks.update('list123', 'webhook456', body: {
        #     events: { subscribe: true, unsubscribe: true }
        #   })
        def update(list_id, webhook_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/webhooks/#{path_escape(webhook_id)}"
          client.patch(path, query: query, body: body, headers: headers)
        end

        # Iterate through all webhooks for a list
        # @param list_id [String] The ID of the Mailchimp list
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @yield [Hash] Each webhook
        # @example Iterate through webhooks
        #   webhooks.each('list123') do |webhook|
        #     puts webhook[:url]
        #   end
        def each(list_id, query: nil, body: nil, headers: nil, &block)
          list_each_item(:webhooks, list_id, query: query, body: body, headers: headers, &block)
        end
      end

      include APIs
      extend APIs
    end
  end
end
