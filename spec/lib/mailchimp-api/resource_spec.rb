# frozen_string_literal: true

RSpec.describe MailchimpAPI::Resource do
  let(:client) { "CLIENT" }
  let(:resource) { described_class.new(client) }

  describe "#client" do
    it "returns initialization var" do
      expect(resource.client).to equal client
    end
  end

  describe ".client" do
    before { MailchimpAPI.client = client }
    after { MailchimpAPI.client = nil }

    it "returns client stored in MailchimpAPI" do
      expect(described_class.client).to equal client
    end
  end
end
