# frozen_string_literal: true

module MailchimpAPI
  # Internal class for building and manipulating URIs
  # @api private
  class URIBuilder
    class << self
      # Builds a URI from base URL, path, and query parameters
      # @param url [String] Base URL
      # @param path [String] Path to append to URL
      # @param query [Hash, nil] Optional query parameters
      # @return [URI] Built URI with query parameters
      # @raise [ArgumentError] if path leads to another host (the API key must not be sent there)
      # @example
      #   URIBuilder.call(
      #     url: "https://api.mailchimp.com/3.0",
      #     path: "lists",
      #     query: { count: 10 }
      #   )
      def call(url:, path:, query:)
        uri =
          if path.start_with?("/")
            call(url: url, path: path[1, path.size - 1], query: nil)
          elsif path.start_with?("0", "1", "2", "3", "4", "5", "6", "7", "8", "9")
            URI.join(url, "/" + path)
          else
            URI.join(url, path)
          end

        raise ArgumentError, "path must lead to #{url}" unless same_origin?(uri, URI(url))

        add_query_params(uri, query)
        uri
      end

      private

      def same_origin?(uri, base_uri)
        uri.scheme == base_uri.scheme && uri.host == base_uri.host && uri.port == base_uri.port
      end

      def add_query_params(uri, query)
        return if !query || query.empty?

        # We should merge query params with uri query params to not remove them
        uri_query_string = uri.query

        if uri_query_string && !uri_query_string.empty?
          old_query = URI.decode_www_form(uri_query_string).to_h
          query = old_query.transform_keys!(&:to_sym).merge!(query.transform_keys(&:to_sym))
        end

        uri.query = URI.encode_www_form(query)
      end
    end
  end
end
