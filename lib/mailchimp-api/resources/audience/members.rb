# frozen_string_literal: true

module MailchimpAPI
  module Audience
    class Members < Resource
      module APIs
        def list(audience_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{audience_id}/members"
          client.get(path, query: query, body: body, headers: headers)
        end

        def create(audience_id, query: nil, body: nil, headers: nil)
          path = "/lists/#{audience_id}/members"
          client.post(path, query: query, body: body, headers: headers)
        end

        def show(audience_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{audience_id}/members/#{subscriber_hash(email)}"
          client.get(path, query: query, body: body, headers: headers)
        end

        def archive(audience_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{audience_id}/members/#{subscriber_hash(email)}"
          client.delete(path, query: query, body: body, headers: headers)
        end

        def update(audience_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{audience_id}/members/#{subscriber_hash(email)}"
          client.patch(path, query: query, body: body, headers: headers)
        end

        def add_or_update(audience_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{audience_id}/members/#{subscriber_hash(email)}"
          client.put(path, query: query, body: body, headers: headers)
        end

        def delete_permanent(audience_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{audience_id}/members/#{subscriber_hash(email)}/actions/delete-permanent"
          client.post(path, query: query, body: body, headers: headers)
        end
      end

      include MailchimpAPI::Audience::Utils
      extend MailchimpAPI::Audience::Utils
      include APIs
      extend APIs
    end
  end
end
