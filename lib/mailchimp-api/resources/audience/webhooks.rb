# frozen_string_literal: true

module MailchimpAPI
  module Audience
    class Webhooks < Resource
      module APIs
        include Pagination::ListEachItemHelper

        def list(list_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{list_id}/webhooks"
          client.get(path, query: query, body: body, headers: headers)
        end

        def create(list_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{list_id}/webhooks"
          client.post(path, query: query, body: body, headers: headers)
        end

        def show(list_id, webhook_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{list_id}/webhooks/#{webhook_id}"
          client.get(path, query: query, body: body, headers: headers)
        end

        def delete(list_id, webhook_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{list_id}/webhooks/#{webhook_id}"
          client.delete(path, query: query, body: body, headers: headers)
        end

        def update(list_id, webhook_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{list_id}/webhooks/#{webhook_id}"
          client.patch(path, query: query, body: body, headers: headers)
        end

        def each(list_id, query: nil, body: nil, headers: nil, &block)
          list_each_item(:webhooks, list_id, query: query, body: body, headers: headers, &block)
        end
      end

      include APIs
      extend APIs
    end
  end
end
