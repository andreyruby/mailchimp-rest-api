# frozen_string_literal: true

module MailchimpAPI
  # Provides methods for interacting with Mailchimp campaign folders
  # Allows to organize your campaigns using folders
  class CampaignFolders < Resource
    # Module with endpoints for CampaignFolders APIs
    module APIs
      include MailchimpAPI::Utils::PathEscape
      include Pagination::ListEachItemHelper

      # List campaign folders
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional request body
      # @param headers [Hash] Optional request headers
      # @return [Response] API response containing campaign folders
      # @example Get campaign folders
      #   campaign_folders.list
      def list(query: nil, body: nil, headers: nil)
        path = "/campaign-folders"
        client.get(path, query: query, body: body, headers: headers)
      end

      # Create a new campaign folder
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Campaign folder attributes
      # @option body [String] :name The name of the folder
      # @param headers [Hash] Optional request headers
      # @return [Response] API response containing the created folder
      # @example Create a new folder
      #   campaign_folders.create(body: {name: 'Product Updates'})
      def create(query: nil, body: nil, headers: nil)
        path = "/campaign-folders"
        client.post(path, query: query, body: body, headers: headers)
      end

      # Show details for a specific campaign folder
      # @param folder_id [String] The ID of the campaign folder
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional request body
      # @param headers [Hash] Optional request headers
      # @return [Response] API response containing campaign folder details
      # @example Get details for a campaign folder
      #   campaign_folders.show('folder789')
      def show(folder_id, query: nil, body: nil, headers: nil)
        path = "/campaign-folders/#{path_escape(folder_id)}"
        client.get(path, query: query, body: body, headers: headers)
      end

      # Delete a campaign folder
      # @param folder_id [String] The ID of the folder
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional request body
      # @param headers [Hash] Optional request headers
      # @return [Response] API response
      # @example Delete a campaign folder
      #   campaign_folders.delete('folder789')
      def delete(folder_id, query: nil, body: nil, headers: nil)
        path = "/campaign-folders/#{path_escape(folder_id)}"
        client.delete(path, query: query, body: body, headers: headers)
      end

      # Update a campaign folder
      # @param folder_id [String] The ID of the folder
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Updated campaign folder attributes
      # @param headers [Hash] Optional request headers
      # @return [Response] API response containing updated campaign folder
      # @example Update a campaign folder name
      #   campaign_folders.update('folder789', body: {
      #     name: 'Updated Interest Name'
      #   })
      def update(folder_id, query: nil, body: nil, headers: nil)
        path = "/campaign-folders/#{path_escape(folder_id)}"
        client.patch(path, query: query, body: body, headers: headers)
      end

      # Iterate through all campaign folders
      # @param list_id [String] The ID of the campaign folders
      # @param query [Hash] Optional query parameters
      # @param body [Hash] Optional request body
      # @param headers [Hash] Optional request headers
      # @yield [Hash] Each campaign folder
      # @example Iterate through all campaign folders
      #   campaign_folders.each do |folder|
      #     puts interest[:name]
      #   end
      def each(query: nil, body: nil, headers: nil, &block)
        list_each_item(:folders, query: query, body: body, headers: headers, &block)
      end
    end

    include APIs
    extend APIs
  end
end
