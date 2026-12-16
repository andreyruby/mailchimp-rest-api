# frozen_string_literal: true

module MailchimpAPI
  # Provides methods for interacting with Mailchimp campaigns
  # Audience allows to store and manage your contacts.
  class Campaigns < Resource
    # Module with endpoints for Campaigns APIs
    module APIs
      include MailchimpAPI::Utils::PathEscape
      include Pagination::ListEachItemHelper

      # List campaigns
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional request body
      # @param headers [Hash] Optional request headers
      # @return [Response] API response containing campaigns
      # @example Get campaigns
      #   campaigns.list
      def list(query: nil, body: nil, headers: nil)
        path = "/campaigns"
        client.get(path, query: query, body: body, headers: headers)
      end

      # Create a new campaign
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Audience attributes
      # @param headers [Hash] Optional request headers
      # @return [Response] API response containing the created folder
      # @example Create a new folder
      #   campaigns.create(body: {name: 'Product Updates'})
      def create(query: nil, body: nil, headers: nil)
        path = "/campaigns"
        client.post(path, query: query, body: body, headers: headers)
      end

      # Show details for a specific campaign
      # @param campaign_id [String] The ID of the campaign
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional request body
      # @param headers [Hash] Optional request headers
      # @return [Response] API response containing campaign details
      # @example Get details for a campaign
      #   campaigns.show('campaign789')
      def show(campaign_id, query: nil, body: nil, headers: nil)
        path = "/campaigns/#{path_escape(campaign_id)}"
        client.get(path, query: query, body: body, headers: headers)
      end

      # Delete a campaign
      # @param campaign_id [String] The ID of the campaign
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional request body
      # @param headers [Hash] Optional request headers
      # @return [Response] API response
      # @example Delete a campaign
      #   campaigns.delete('campaign789')
      def delete(campaign_id, query: nil, body: nil, headers: nil)
        path = "/campaigns/#{path_escape(campaign_id)}"
        client.delete(path, query: query, body: body, headers: headers)
      end

      # Update campaign settings
      # @param campaign_id [String] The ID of the campaign
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Updated campaign attributes
      # @param headers [Hash] Optional request headers
      # @return [Response] API response containing updated campaign
      # @example Update a campaign title
      #   campaigns.update('campaign789', body: {
      #     settings: { title: 'Updated Title' }
      #   })
      def update(campaign_id, query: nil, body: nil, headers: nil)
        path = "/campaigns/#{path_escape(campaign_id)}"
        client.patch(path, query: query, body: body, headers: headers)
      end

      # Iterate through all campaigns
      # @param campaign_id [String] The ID of the campaign
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional request body
      # @param headers [Hash] Optional request headers
      # @yield [Hash] Each campaign
      # @example Iterate through all campaigns
      #   campaigns.each do |campaign|
      #     puts campaign[:name]
      #   end
      def each(query: nil, body: nil, headers: nil, &block)
        list_each_item(:campaigns, query: query, body: body, headers: headers, &block)
      end

      # Cancel campaign [Mailchimp Pro]
      # Cancel a campaign after you send, before all of your recipients receive it.
      #
      # @param campaign_id [String] The ID of the campaign
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional body parameters
      # @param headers [Hash] Optional request headers
      # @return [Response] API response with no content (204)
      # @example Cancel sending campaign
      #   campaigns.cancel_send('campaign789')
      def cancel_send(campaign_id, query: nil, body: nil, headers: nil)
        path = "/campaigns/#{path_escape(campaign_id)}/actions/cancel-send"
        client.post(path, query: query, body: body, headers: headers)
      end

      # Send campaign
      # For RSS Campaigns, the campaign will send according to its schedule.
      # All other campaigns will send immediately.
      #
      # @param campaign_id [String] The ID of the campaign
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional body parameters
      # @param headers [Hash] Optional request headers
      # @return [Response] API response with no content (204)
      # @example Send campaign
      #   campaigns.action_send('campaign789')
      def action_send(campaign_id, query: nil, body: nil, headers: nil)
        path = "/campaigns/#{path_escape(campaign_id)}/actions/send"
        client.post(path, query: query, body: body, headers: headers)
      end

      # Schedule campaign
      # Schedule a campaign for delivery.
      # If you're using Multivariate Campaigns to test send times or sending RSS Campaigns, use the send action instead.
      #
      # @param campaign_id [String] The ID of the campaign
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional body parameters
      # @param headers [Hash] Optional request headers
      # @return [Response] API response with no content (204)
      # @example Schedule campaign
      #   campaigns.schedule('campaign789')
      def schedule(campaign_id, query: nil, body: nil, headers: nil)
        path = "/campaigns/#{path_escape(campaign_id)}/actions/schedule"
        client.post(path, query: query, body: body, headers: headers)
      end

      # Unschedule campaign
      # Unschedule a scheduled campaign that hasn't started sending.
      #
      # @param campaign_id [String] The ID of the campaign
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional body parameters
      # @param headers [Hash] Optional request headers
      # @return [Response] API response with no content (204)
      # @example Unschedule campaign
      #   campaigns.unschedule('campaign789')
      def unschedule(campaign_id, query: nil, body: nil, headers: nil)
        path = "/campaigns/#{path_escape(campaign_id)}/actions/unschedule"
        client.post(path, query: query, body: body, headers: headers)
      end

      # Pause RSS campaign
      #
      # @param campaign_id [String] The ID of the campaign
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional body parameters
      # @param headers [Hash] Optional request headers
      # @return [Response] API response with no content (204)
      # @example Pause campaign
      #   campaigns.pause('campaign789')
      def pause(campaign_id, query: nil, body: nil, headers: nil)
        path = "/campaigns/#{path_escape(campaign_id)}/actions/pause"
        client.post(path, query: query, body: body, headers: headers)
      end

      # Resume RSS campaign
      #
      # @param campaign_id [String] The ID of the campaign
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional body parameters
      # @param headers [Hash] Optional request headers
      # @return [Response] API response with no content (204)
      # @example Resume campaign
      #   campaigns.resume('campaign789')
      def resume(campaign_id, query: nil, body: nil, headers: nil)
        path = "/campaigns/#{path_escape(campaign_id)}/actions/resume"
        client.post(path, query: query, body: body, headers: headers)
      end

      # Replicate campaign
      # Replicate a campaign in saved or send status.
      #
      # @param campaign_id [String] The ID of the campaign
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional body parameters
      # @param headers [Hash] Optional request headers
      # @return [Response] API response with new campaign details
      # @example Replicate campaign
      #   campaigns.replicate('campaign789')
      def replicate(campaign_id, query: nil, body: nil, headers: nil)
        path = "/campaigns/#{path_escape(campaign_id)}/actions/replicate"
        client.post(path, query: query, body: body, headers: headers)
      end

      # Send test email
      #
      # @param campaign_id [String] The ID of the campaign
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional body parameters
      # @param headers [Hash] Optional request headers
      # @return [Response] API response with no content (204)
      # @example Send test email
      #   campaigns.test('campaign789', body: { test_emails: ["user1@example.com"], send_type: "html" })
      def test(campaign_id, query: nil, body: nil, headers: nil)
        path = "/campaigns/#{path_escape(campaign_id)}/actions/test"
        client.post(path, query: query, body: body, headers: headers)
      end

      # Resend campaign
      # Replicates campaign and resends it to non-openers, new subscribers, non-clickers or non-purchasers
      #
      # @param campaign_id [String] The ID of the campaign
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional body parameters
      # @param headers [Hash] Optional request headers
      # @return [Response] API response with new campaign details
      # @example Resend campaign to new subscribers
      #   campaigns.resend('campaign789', body: { shortcut_type: 'to_new_subscribers' })
      def resend(campaign_id, query: nil, body: nil, headers: nil)
        path = "/campaigns/#{path_escape(campaign_id)}/actions/create-resend"
        client.post(path, query: query, body: body, headers: headers)
      end
    end

    include APIs
    extend APIs
  end
end
