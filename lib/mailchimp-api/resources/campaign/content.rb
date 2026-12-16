# frozen_string_literal: true

module MailchimpAPI
  # Contains classes related to Campaign APIs collection
  module Campaign
    # Provides methods for interacting with Mailchimp campaign content
    class Content < Resource
      # Module with endpoints for Campaign::Content APIs
      module APIs
        include MailchimpAPI::Utils::PathEscape

        # Get campaign content
        # @param campaign_id [String] The ID of the campaign
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing campaign content details
        # @example Get the the HTML and plain-text content for a campaign.
        #   campaign_content.show('campaign789')
        def show(campaign_id, query: nil, body: nil, headers: nil)
          path = "/campaigns/#{path_escape(campaign_id)}/content"
          client.get(path, query: query, body: body, headers: headers)
        end

        # Set campaign content
        # @param campaign_id [String] The ID of the campaign
        # @param query [Hash] Optional query parameters
        # @param body [Hash] New campaign content data
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing updated campaign content details
        # @example Set a campaign plain-text and HTML content
        #   campaigns.update('campaign789', body: {
        #     plain_text: 'Plain Text', html: { "<p>Raw HTML</p>" }
        #   })
        def update(campaign_id, query: nil, body: nil, headers: nil)
          path = "/campaigns/#{path_escape(campaign_id)}/content"
          client.put(path, query: query, body: body, headers: headers)
        end
      end

      include APIs
      extend APIs
    end
  end
end
