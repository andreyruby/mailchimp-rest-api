# frozen_string_literal: true

RSpec.describe MailchimpAPI::Utils::PathEscape do
  describe ".call" do
    {
      "abc123" => "abc123",
      123 => "123",
      "a-b_c.d~e" => "a-b_c.d%7Ee",
      "../campaigns/1" => "..%2Fcampaigns%2F1",
      "1?count=10" => "1%3Fcount%3D10",
      "1#frag" => "1%23frag",
      "a b" => "a%20b",
      "50%" => "50%25",
      "." => "%2E",
      ".." => "%2E%2E",
      "..." => "...",
      "" => ""
    }.each do |value, escaped|
      it "escapes #{value.inspect} as #{escaped.inspect}" do
        expect(described_class.call(value)).to eq escaped
      end
    end
  end

  it "keeps the request on the resource path" do
    path = "/lists/#{described_class.call("..")}/members"
    uri = MailchimpAPI::URIBuilder.call(url: "https://us1.api.mailchimp.com/3.0/", path: path, query: nil)

    expect(uri.to_s).to eq "https://us1.api.mailchimp.com/3.0/lists/%2E%2E/members"
  end
end
