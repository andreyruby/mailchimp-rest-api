# frozen_string_literal: true

module MailchimpAPI
  module Audience
    # Provides methods for interacting with Mailchimp interest categories
    # Interest categories help organize groups of interests that subscribers can opt into
    class InterestCategories < Resource
      # Module with endpoints for InterestCategories
      module APIs
        include MailchimpAPI::Utils::PathEscape
        include Pagination::ListEachItemHelper

        # List interest categories for a specific list
        # @param list_id [String] The ID of the Mailchimp list
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing interest categories
        # @example Get interest categories for a list
        #   interest_categories.list('list123')
        def list(list_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/interest-categories"
          client.get(path, query: query, body: body, headers: headers)
        end

        # Create a new interest category
        # @param list_id [String] The ID of the Mailchimp list
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Interest category attributes
        # @option body [String] :title The title of the interest category
        # @option body [String] :type The type of interest category (checkboxes, dropdown, radio, hidden)
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing the created interest category
        # @example Create a checkbox interest category
        #   interest_categories.create('list123', body: {
        #     title: 'Favorite Products',
        #     type: 'checkboxes'
        #   })
        def create(list_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/interest-categories"
          client.post(path, query: query, body: body, headers: headers)
        end

        # Show details for a specific interest category
        # @param list_id [String] The ID of the Mailchimp list
        # @param interest_category_id [String] The ID of the interest category
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing interest category details
        # @example Get details for an interest category
        #   interest_categories.show('list123', 'category456')
        def show(list_id, interest_category_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/interest-categories/#{path_escape(interest_category_id)}"
          client.get(path, query: query, body: body, headers: headers)
        end

        # Delete an interest category
        # @param list_id [String] The ID of the Mailchimp list
        # @param interest_category_id [String] The ID of the interest category to delete
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response
        # @example Delete an interest category
        #   interest_categories.delete('list123', 'category456')
        def delete(list_id, interest_category_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/interest-categories/#{path_escape(interest_category_id)}"
          client.delete(path, query: query, body: body, headers: headers)
        end

        # Update an interest category
        # @param list_id [String] The ID of the Mailchimp list
        # @param interest_category_id [String] The ID of the interest category to update
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Updated interest category attributes
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing updated interest category
        # @example Update an interest category title
        #   interest_categories.update('list123', 'category456', body: {
        #     title: 'Updated Category Name'
        #   })
        def update(list_id, interest_category_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{path_escape(list_id)}/interest-categories/#{path_escape(interest_category_id)}"
          client.patch(path, query: query, body: body, headers: headers)
        end

        # Iterate through all interest categories for a list
        # @param list_id [String] The ID of the Mailchimp list
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @yield [Hash] Each interest category
        # @example Iterate through interest categories
        #   interest_categories.each('list123') do |category|
        #     puts category[:title]
        #   end
        def each(list_id, query: nil, body: nil, headers: nil, &block)
          list_each_item(:categories, list_id, query: query, body: body, headers: headers, &block)
        end
      end

      include APIs
      extend APIs
    end
  end
end
