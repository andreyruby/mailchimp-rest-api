# frozen_string_literal: true

module MailchimpAPI
  module Audience
    class Members < Resource
      module APIs
        include Pagination::ListEachItemHelper

        def list(list_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{list_id}/members"
          client.get(path, query: query, body: body, headers: headers)
        end

        def create(list_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{list_id}/members"
          client.post(path, query: query, body: body, headers: headers)
        end

        def show(list_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{list_id}/members/#{subscriber_hash(email)}"
          client.get(path, query: query, body: body, headers: headers)
        end

        def archive(list_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{list_id}/members/#{subscriber_hash(email)}"
          client.delete(path, query: query, body: body, headers: headers)
        end

        def update(list_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{list_id}/members/#{subscriber_hash(email)}"
          client.patch(path, query: query, body: body, headers: headers)
        end

        def add_or_update(list_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{list_id}/members/#{subscriber_hash(email)}"
          client.put(path, query: query, body: body, headers: headers)
        end

        def delete_permanent(list_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{list_id}/members/#{subscriber_hash(email)}/actions/delete-permanent"
          client.post(path, query: query, body: body, headers: headers)
        end

        def each(list_id, query: nil, body: nil, headers: nil, &block)
          list_each_item(:members, list_id, query: query, body: body, headers: headers, &block)
        end
      end

      include MailchimpAPI::Audience::Utils
      extend MailchimpAPI::Audience::Utils
      include APIs
      extend APIs
    end
  end
end
