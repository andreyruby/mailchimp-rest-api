# frozen_string_literal: true

module MailchimpAPI
  module Audience
    # Provides methods for interacting with Mailchimp interests
    # Interests allow subscribers to opt into specific content categories
    class Interests < Resource
      # Module with endpoints for Interests APIs
      module APIs
        include MailchimpAPI::Utils::IDValidation
        include Pagination::ListEachItemHelper

        # List interests in a specific interest category
        # @param list_id [String] The ID of the Mailchimp list
        # @param interest_category_id [String] The ID of the interest category
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing interests
        # @example Get interests in a category
        #   interests.list('4ca5becb8d', '355a72bfc3')
        def list(list_id, interest_category_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{hex_id(list_id)}/interest-categories/#{hex_id(interest_category_id)}/interests"
          client.get(path, query: query, body: body, headers: headers)
        end

        # Create a new interest
        # @param list_id [String] The ID of the Mailchimp list
        # @param interest_category_id [String] The ID of the interest category
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Interest attributes
        # @option body [String] :name The name of the interest
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing the created interest
        # @example Create a new interest
        #   interests.create('4ca5becb8d', '355a72bfc3', body: {
        #     name: 'Product Updates'
        #   })
        def create(list_id, interest_category_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{hex_id(list_id)}/interest-categories/#{hex_id(interest_category_id)}/interests"
          client.post(path, query: query, body: body, headers: headers)
        end

        # Show details for a specific interest
        # @param list_id [String] The ID of the Mailchimp list
        # @param interest_category_id [String] The ID of the interest category
        # @param interest_id [String] The ID of the interest
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing interest details
        # @example Get details for an interest
        #   interests.show('4ca5becb8d', '355a72bfc3', '9143cf3bd1')
        def show(list_id, interest_category_id, interest_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{hex_id(list_id)}/interest-categories/#{hex_id(interest_category_id)}/interests/#{hex_id(interest_id)}"
          client.get(path, query: query, body: body, headers: headers)
        end

        # Delete an interest
        # @param list_id [String] The ID of the Mailchimp list
        # @param interest_category_id [String] The ID of the interest category
        # @param interest_id [String] The ID of the interest to delete
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @return [Response] API response
        # @example Delete an interest
        #   interests.delete('4ca5becb8d', '355a72bfc3', '9143cf3bd1')
        def delete(list_id, interest_category_id, interest_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{hex_id(list_id)}/interest-categories/#{hex_id(interest_category_id)}/interests/#{hex_id(interest_id)}"
          client.delete(path, query: query, body: body, headers: headers)
        end

        # Update an interest
        # @param list_id [String] The ID of the Mailchimp list
        # @param interest_category_id [String] The ID of the interest category
        # @param interest_id [String] The ID of the interest to update
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Updated interest attributes
        # @param headers [Hash] Optional request headers
        # @return [Response] API response containing updated interest
        # @example Update an interest name
        #   interests.update('4ca5becb8d', '355a72bfc3', '9143cf3bd1', body: {
        #     name: 'Updated Interest Name'
        #   })
        def update(list_id, interest_category_id, interest_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{hex_id(list_id)}/interest-categories/#{hex_id(interest_category_id)}/interests/#{hex_id(interest_id)}"
          client.patch(path, query: query, body: body, headers: headers)
        end

        # Iterate through all interests in an interest category
        # @param list_id [String] The ID of the Mailchimp list
        # @param query [Hash] Optional query parameters
        # @param body [Hash] Optional request body
        # @param headers [Hash] Optional request headers
        # @yield [Hash] Each interest
        # @example Iterate through interest in category
        #   interests.each('4ca5becb8d') do |interest|
        #     puts interest[:name]
        #   end
        def each(list_id, interest_category_id, query: nil, body: nil, headers: nil, &block)
          list_each_item(:interests, list_id, interest_category_id, query: query, body: body, headers: headers, &block)
        end
      end

      include APIs
      extend APIs
    end
  end
end
