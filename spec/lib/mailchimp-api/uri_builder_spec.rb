# frozen_string_literal: true

RSpec.describe MailchimpAPI::URIBuilder do
  let(:url) { "https://us1.api.mailchimp.com/3.0/" }

  def build(path)
    described_class.call(url: url, path: path, query: query)
  end

  context "with no query" do
    let(:query) { nil }

    it "constructs valid uri" do
      expect(build("foobar").to_s).to eq "https://us1.api.mailchimp.com/3.0/foobar"
      expect(build("foo/bar").to_s).to eq "https://us1.api.mailchimp.com/3.0/foo/bar"

      expect(build("/foobar").to_s).to eq "https://us1.api.mailchimp.com/3.0/foobar"
      expect(build("/foo/bar").to_s).to eq "https://us1.api.mailchimp.com/3.0/foo/bar"

      expect(build("1.0/foobar").to_s).to eq "https://us1.api.mailchimp.com/1.0/foobar"
      expect(build("2.0/foobar").to_s).to eq "https://us1.api.mailchimp.com/2.0/foobar"
      expect(build("3.0/foobar").to_s).to eq "https://us1.api.mailchimp.com/3.0/foobar"
      expect(build("4.0/foobar").to_s).to eq "https://us1.api.mailchimp.com/4.0/foobar"

      expect(build("/1.0/foobar").to_s).to eq "https://us1.api.mailchimp.com/1.0/foobar"
      expect(build("/2.0/foobar").to_s).to eq "https://us1.api.mailchimp.com/2.0/foobar"
      expect(build("/3.0/foobar").to_s).to eq "https://us1.api.mailchimp.com/3.0/foobar"
      expect(build("/4.0/foobar").to_s).to eq "https://us1.api.mailchimp.com/4.0/foobar"

      expect(build("http://www.example.com/foobar").to_s).to eq "http://www.example.com/foobar"
    end
  end

  context "with query" do
    let(:query) { {count: 10, offset: 3} }

    it "constructs valid uri" do
      expect(build("foobar").to_s).to eq "https://us1.api.mailchimp.com/3.0/foobar?count=10&offset=3"
      expect(build("/foobar").to_s).to eq "https://us1.api.mailchimp.com/3.0/foobar?count=10&offset=3"
      expect(build("3.0/foobar").to_s).to eq "https://us1.api.mailchimp.com/3.0/foobar?count=10&offset=3"
      expect(build("/3.0/foobar").to_s).to eq "https://us1.api.mailchimp.com/3.0/foobar?count=10&offset=3"
    end
  end
end
