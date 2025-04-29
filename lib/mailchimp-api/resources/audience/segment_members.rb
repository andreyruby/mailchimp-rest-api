# frozen_string_literal: true

module MailchimpAPI
  module Audience
    class SegmentMembers < Resource
      module APIs
        include Pagination::ListEachItemHelper
        include MailchimpAPI::Audience::Utils

        def list(list_id, segment_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{list_id}/segments/#{segment_id}/members"
          client.get(path, query: query, body: body, headers: headers)
        end

        def create(list_id, segment_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{list_id}/segments/#{segment_id}/members"
          client.post(path, query: query, body: body, headers: headers)
        end

        def delete(list_id, segment_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{list_id}/segments/#{segment_id}/members/#{subscriber_hash(email)}"
          client.delete(path, query: query, body: body, headers: headers)
        end

        def each(list_id, segment_id, query: nil, body: nil, headers: nil, &block)
          list_each_item(:members, list_id, segment_id, query: query, body: body, headers: headers, &block)
        end
      end

      include APIs
      extend APIs
    end
  end
end
