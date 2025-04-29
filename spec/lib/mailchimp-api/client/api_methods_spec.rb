# frozen_string_literal: true

require "spec_helper"

RSpec.describe MailchimpAPI::Client::APIMethods do
  let(:client) { MailchimpAPI::Client.new(api_key: "test-key-us1") }

  describe "resource shortcuts" do
    it "returns audience_interest_categories resource" do
      expect(client.audience_interest_categories).to be_a(MailchimpAPI::Audience::InterestCategories)
    end

    it "returns audience_interests resource" do
      expect(client.audience_interests).to be_a(MailchimpAPI::Audience::Interests)
    end

    it "returns audience_member_tags resource" do
      expect(client.audience_member_tags).to be_a(MailchimpAPI::Audience::MemberTags)
    end

    it "returns audience_members resource" do
      expect(client.audience_members).to be_a(MailchimpAPI::Audience::Members)
    end

    it "returns audience_webhooks resource" do
      expect(client.audience_webhooks).to be_a(MailchimpAPI::Audience::Webhooks)
    end

    it "returns audience_segments resource" do
      expect(client.audience_segments).to be_a(MailchimpAPI::Audience::Segments)
    end

    it "returns audience_segment_members resource" do
      expect(client.audience_segment_members).to be_a(MailchimpAPI::Audience::SegmentMembers)
    end
  end
end
