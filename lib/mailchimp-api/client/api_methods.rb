# frozen_string_literal: true

module MailchimpAPI
  class Client
    #
    # Methods to access API resources
    #
    module APIMethods
      def audience_interest_categories
        Audience::InterestCategories.new(self)
      end

      def audience_interests
        Audience::Interests.new(self)
      end

      def audience_member_tags
        Audience::MemberTags.new(self)
      end

      def audience_members
        Audience::Members.new(self)
      end

      def audience_webhooks
        Audience::Webhooks.new(self)
      end
    end
  end
end
