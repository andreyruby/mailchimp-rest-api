# frozen_string_literal: true

module MailchimpAPI
  class Client
    # Methods to access Mailchimp API resources
    module APIMethods
      # Returns a new instance of Audience::InterestCategories
      # @return [Audience::InterestCategories] Interest categories resource
      # @example
      #   client.audience_interest_categories # => #<MailchimpAPI::Audience::InterestCategories>
      def audience_interest_categories
        Audience::InterestCategories.new(self)
      end

      # Returns a new instance of Audience::Interests
      # @return [Audience::Interests] Interests resource
      # @example
      #   client.audience_interests # => #<MailchimpAPI::Audience::Interests>
      def audience_interests
        Audience::Interests.new(self)
      end

      # Returns a new instance of Audience::MemberTags
      # @return [Audience::MemberTags] Member tags resource
      # @example
      #   client.audience_member_tags # => #<MailchimpAPI::Audience::MemberTags>
      def audience_member_tags
        Audience::MemberTags.new(self)
      end

      # Returns a new instance of Audience::Members
      # @return [Audience::Members] Members resource
      # @example
      #   client.audience_members # => #<MailchimpAPI::Audience::Members>
      def audience_members
        Audience::Members.new(self)
      end

      # Returns a new instance of Audience::Segments
      # @return [Audience::Segments] Segments resource
      # @example
      #   client.audience_segments # => #<MailchimpAPI::Audience::Segments>
      def audience_segments
        Audience::Segments.new(self)
      end

      # Returns a new instance of Audience::SegmentMembers
      # @return [Audience::SegmentMembers] Segment members resource
      # @example
      #   client.audience_segment_members # => #<MailchimpAPI::Audience::SegmentMembers>
      def audience_segment_members
        Audience::SegmentMembers.new(self)
      end

      # Returns a new instance of Audience::Webhooks
      # @return [Audience::Webhooks] Webhooks resource
      # @example
      #   client.audience_webhooks # => #<MailchimpAPI::Audience::Webhooks>
      def audience_webhooks
        Audience::Webhooks.new(self)
      end
    end
  end
end
