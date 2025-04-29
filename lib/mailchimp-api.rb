# frozen_string_literal: true

require "forwardable"

# Main module for the Mailchimp REST API client
# @api public
module MailchimpAPI
  # Current Mailchimp API version
  API_VERSION = "3.0"

  class << self
    extend Forwardable

    # @!attribute [w] client
    # Sets the client instance for the MailchimpAPI module
    # @param value [Client] the client instance to set
    attr_writer :client

    # @!group HTTP Methods

    # @!method post
    # Delegates POST requests to the client
    # @return [Response] API response
    # @see Client#post
    def_delegators :@client, :post

    # @!method get
    # Delegates GET requests to the client
    # @return [Response] API response
    # @see Client#get
    def_delegators :@client, :get

    # @!method patch
    # Delegates PATCH requests to the client
    # @return [Response] API response
    # @see Client#patch
    def_delegators :@client, :patch

    # @!method put
    # Delegates PUT requests to the client
    # @return [Response] API response
    # @see Client#put
    def_delegators :@client, :put

    # @!method delete
    # Delegates DELETE requests to the client
    # @return [Response] API response
    # @see Client#delete
    def_delegators :@client, :delete

    # @!endgroup

    # @!group Batch Methods

    # @!method batch
    # Sends batch request
    # @return [Response] API response
    # @see Client#batch
    def_delegators :@client, :batch

    # @!method batch_get_request
    # Prepares a GET request for batch operation
    # @return [BatchRequest] batch request instance
    # @see Client#batch_get_request
    def_delegators :@client, :batch_get_request

    # @!method batch_post_request
    # Prepares a POST request for batch operation
    # @return [BatchRequest] batch request instance
    # @see Client#batch_post_request
    def_delegators :@client, :batch_post_request

    # @!method batch_put_request
    # Prepares a PUT request for batch operation
    # @return [BatchRequest] batch request instance
    # @see Client#batch_put_request
    def_delegators :@client, :batch_put_request

    # @!method batch_patch_request
    # Prepares a PATCH request for batch operation
    # @return [BatchRequest] batch request instance
    # @see Client#batch_patch_request
    def_delegators :@client, :batch_patch_request

    # @!method batch_delete_request
    # Prepares a DELETE request for batch operation
    # @return [BatchRequest] batch request instance
    # @see Client#batch_delete_request
    def_delegators :@client, :batch_delete_request

    # @!endgroup

    # @!group API Resources

    # @!method audience_interest_categories
    # Builds audience interest categories API resource
    # @return [Audience::InterestCategories]
    #   the interest categories APIs collection
    # @see Audience::InterestCategories#audience_interest_categories
    def_delegators :@client, :audience_interest_categories

    # @!method audience_interests
    # Builds audience interests API resource
    # @return [Audience::Interests]
    #   the interests APIs collection
    # @see Audience::Interests#audience_interests
    def_delegators :@client, :audience_interests

    # @!method audience_member_tags
    # Builds audience member tags API resource
    # @return [Audience::MemberTags]
    #   the member tags APIs collection
    # @see Audience::MemberTags#audience_member_tags
    def_delegators :@client, :audience_member_tags

    # @!method audience_members
    # Builds audience members API resource
    # @return [Audience::Members]
    #   the members APIs collection
    # @see Audience::Members#audience_members
    def_delegators :@client, :audience_members

    # @!method audience_segment_members
    # Builds audience segment members API resource
    # @return [Audience::SegmentMembers]
    #   the segment members APIs collection
    # @see Audience::SegmentMembers#audience_segment_members
    def_delegators :@client, :audience_segment_members

    # @!method audience_segments
    # Builds audience segments API resource
    # @return [Audience::Segments]
    #   the segments APIs collection
    # @see Audience::Segments#audience_segments
    def_delegators :@client, :audience_segments

    # @!method audience_webhooks
    # Builds audience webhooks API resource
    # @return [Audience::Webhooks]
    #   the webhooks APIs collection
    # @see Audience::Webhooks#audience_webhooks
    def_delegators :@client, :audience_webhooks

    # @!endgroup

    # Returns the configured client instance
    # @raise [RuntimeError] if client is not configured
    # @return [Client] the configured client instance
    # @example
    #   MailchimpAPI.client # => #<MailchimpAPI::Client>
    def client
      raise "#{name}.client must be set" unless @client

      @client
    end
  end
end

require_relative "mailchimp-api/pagination/list_each_item_helper"
require_relative "mailchimp-api/pagination/prepare_query_params"
require_relative "mailchimp-api/resource"
require_relative "mailchimp-api/resources/audience/utils/subscriber_hash"
require_relative "mailchimp-api/resources/audience/interest_categories"
require_relative "mailchimp-api/resources/audience/interests"
require_relative "mailchimp-api/resources/audience/member_tags"
require_relative "mailchimp-api/resources/audience/members"
require_relative "mailchimp-api/resources/audience/webhooks"
require_relative "mailchimp-api/resources/audience/segments"
require_relative "mailchimp-api/resources/audience/segment_members"
require_relative "mailchimp-api/batch_request"
require_relative "mailchimp-api/client/api_methods"
require_relative "mailchimp-api/client/batch_methods"
require_relative "mailchimp-api/client"
require_relative "mailchimp-api/config"
require_relative "mailchimp-api/error"
require_relative "mailchimp-api/failed_request_error_builder"
require_relative "mailchimp-api/network_error_builder"
require_relative "mailchimp-api/request"
require_relative "mailchimp-api/request_executor"
require_relative "mailchimp-api/response"
require_relative "mailchimp-api/uri_builder"
