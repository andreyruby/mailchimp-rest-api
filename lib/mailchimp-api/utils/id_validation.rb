# frozen_string_literal: true

module MailchimpAPI
  # Namespace for utils shared by all API resources
  # @api private
  module Utils
    # Validates IDs put into request paths, so that an ID such as
    # "../campaigns/1" or "1?count=10" can't change the requested endpoint.
    #
    # Mailchimp documents path IDs only as strings. The IDs it returns are hex
    # strings (lists, campaigns, folders, interest categories, interests,
    # webhooks, e.g. "4ca5becb8d") or integers (segments, merge fields).
    # Include it to get the private #hex_id and #numeric_id helpers.
    # @api private
    module IDValidation
      # Hexadecimal ID format, case insensitive and of any length
      HEX_ID = /\A\h+\z/

      # Numeric ID format
      NUMERIC_ID = /\A\d+\z/

      class << self
        # Validates hexadecimal ID
        # @param value [String] ID, e.g. "4ca5becb8d"
        # @return [String] ID as a string
        # @raise [ArgumentError] if ID is not hexadecimal
        # @example
        #   MailchimpAPI::Utils::IDValidation.hex("4ca5becb8d") # => "4ca5becb8d"
        def hex(value)
          validate(value, HEX_ID, "hexadecimal")
        end

        # Validates numeric ID
        # @param value [Integer, String] ID, e.g. 42 or "42"
        # @return [String] ID as a string
        # @raise [ArgumentError] if ID is not a non-negative integer
        # @example
        #   MailchimpAPI::Utils::IDValidation.numeric(42) # => "42"
        def numeric(value)
          validate(value, NUMERIC_ID, "numeric")
        end

        private

        def validate(value, format, format_name)
          id = value.to_s
          raise ArgumentError, "Invalid ID #{value.inspect}: must be #{format_name}" unless format.match?(id)

          id
        end
      end

      private

      def hex_id(value)
        IDValidation.hex(value)
      end

      def numeric_id(value)
        IDValidation.numeric(value)
      end
    end
  end
end
