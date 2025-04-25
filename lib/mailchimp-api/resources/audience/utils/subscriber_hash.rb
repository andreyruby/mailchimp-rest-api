# frozen_string_literal: true

require "digest"

module MailchimpAPI
  module Audience
    module Utils
      class SubscriberHash
        def self.call(email)
          Digest::MD5.hexdigest(email.downcase)
        end
      end

      private

      def subscriber_hash(email)
        SubscriberHash.call(email)
      end
    end
  end
end
