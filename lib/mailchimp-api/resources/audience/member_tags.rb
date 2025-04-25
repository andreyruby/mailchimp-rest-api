# frozen_string_literal: true

module MailchimpAPI
  module Audience
    class MemberTags < Resource
      module APIs
        def list(audience_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{audience_id}/members/#{subscriber_hash(email)}/tags"
          client.get(path, query: query, body: body, headers: headers)
        end

        def create(audience_id, email, query: nil, body: nil, headers: nil)
          path = "/lists/#{audience_id}/members/#{subscriber_hash(email)}/tags"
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
