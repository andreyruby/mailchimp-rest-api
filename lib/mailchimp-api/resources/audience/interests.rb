# frozen_string_literal: true

module MailchimpAPI
  module Audience
    class Interests < Resource
      module APIs
        include Pagination::ListEachItemHelper

        def list(list_id, interest_category_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{list_id}/interest-categories/#{interest_category_id}/interests"
          client.get(path, query: query, body: body, headers: headers)
        end

        def create(list_id, interest_category_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{list_id}/interest-categories/#{interest_category_id}/interests"
          client.post(path, query: query, body: body, headers: headers)
        end

        def show(list_id, interest_category_id, interest_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{list_id}/interest-categories/#{interest_category_id}/interests/#{interest_id}"
          client.get(path, query: query, body: body, headers: headers)
        end

        def delete(list_id, interest_category_id, interest_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{list_id}/interest-categories/#{interest_category_id}/interests/#{interest_id}"
          client.delete(path, query: query, body: body, headers: headers)
        end

        def update(list_id, interest_category_id, interest_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{list_id}/interest-categories/#{interest_category_id}/interests/#{interest_id}"
          client.patch(path, query: query, body: body, headers: headers)
        end

        def each(list_id, interest_category_id, query: nil, body: nil, headers: nil, &block)
          list_each_item(:interests, list_id, interest_category_id, query: query, body: body, headers: headers, &block)
        end
      end

      include APIs
      extend APIs
    end
  end
end
