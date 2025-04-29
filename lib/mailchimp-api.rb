# frozen_string_literal: true

require "forwardable"

module MailchimpAPI
  API_VERSION = "3.0"

  class << self
    extend Forwardable

    attr_writer :client

    # HTTP methods
    def_delegators :@client,
      :post,
      :get,
      :patch,
      :put,
      :delete

    # Batch methods
    def_delegators :@client,
      :batch,
      :batch_get_request,
      :batch_post_request,
      :batch_put_request,
      :batch_patch_request,
      :batch_delete_request

    # Resources
    def_delegators :@client,
      :audience_interest_categories,
      :audience_interests,
      :audience_member_tags,
      :audience_members,
      :audience_segment_members,
      :audience_segments,
      :audience_webhooks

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
