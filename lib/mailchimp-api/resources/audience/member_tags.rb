# frozen_string_literal: true

module MailchimpAPI
  module Audience
    class MemberTags < Resource
      module APIs
        include Pagination::ListEachItemHelper

        def list(list_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{list_id}/members/#{subscriber_hash(email)}/tags"
          client.get(path, query: query, body: body, headers: headers)
        end

        def create(list_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{list_id}/members/#{subscriber_hash(email)}/tags"
          client.post(path, query: query, body: body, headers: headers)
        end

        def each(list_id, email, query: nil, body: nil, headers: nil, &block)
          list_each_item(:tags, list_id, email, query: query, body: body, headers: headers, &block)
        end
      end

      include MailchimpAPI::Audience::Utils
      extend MailchimpAPI::Audience::Utils
      include APIs
      extend APIs
    end
  end
end
