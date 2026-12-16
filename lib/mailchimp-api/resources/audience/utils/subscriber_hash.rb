# frozen_string_literal: true

require "digest"

module MailchimpAPI
  module Audience
    # Namespace for utils that are required for Audience APIs collection
    # @api private
    module Utils
      # Internal class for generating MD5 hashes of email addresses
      # @api private
      class SubscriberHash
        class << self
          # Generates an MD5 hash of a lowercase email address
          # @param email [String] Email address to hash
          # @return [String] MD5 hash of the lowercase email
          # @example
          #   SubscriberHash.call("User@Example.com") # => "b58996c504c5638798eb6b511e6f49af"
          def call(email)
            Digest::MD5.hexdigest(email.downcase)
          end
        end
      end

      private

      def subscriber_hash(email)
        SubscriberHash.call(email)
      end
    end
  end
end
