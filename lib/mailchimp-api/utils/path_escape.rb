# frozen_string_literal: true

require "uri"

module MailchimpAPI
  # Namespace for utils shared by all API resources
  # @api private
  module Utils
    # Escapes IDs put into request paths, so that an ID such as
    # "../campaigns/1" or "1?count=10" can't change the requested endpoint.
    # Include it to get the private #path_escape helper.
    # @api private
    module PathEscape
      # Escapes a value to be used as one URL path segment
      # @param value [#to_s] Value, usually a resource ID
      # @return [String] Escaped path segment
      # @example
      #   MailchimpAPI::Utils::PathEscape.call("../campaigns") # => "..%2Fcampaigns"
      def self.call(value)
        segment = URI.encode_uri_component(value.to_s)
        # "." and ".." are dot-segments, which would be resolved to parent paths
        /\A\.{1,2}\z/.match?(segment) ? segment.gsub(".", "%2E") : segment
      end

      private

      def path_escape(value)
        PathEscape.call(value)
      end
    end
  end
end
