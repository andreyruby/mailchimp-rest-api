# frozen_string_literal: true

module MailchimpAPI
  class Resource
    # @return current client
    attr_reader :client

    # Initializes Resource
    #
    # @param client [Client] current client
    #
    # @return [Collection] APIs collection
    #
    def initialize(client)
      @client = client
    end

    # @return global client
    def self.client
      MailchimpAPI.client
    end
  end
end
