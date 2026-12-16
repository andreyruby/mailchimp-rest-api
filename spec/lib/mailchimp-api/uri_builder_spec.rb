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

      expect(build("https://us1.api.mailchimp.com/3.0/foobar").to_s).to eq "https://us1.api.mailchimp.com/3.0/foobar"

      # leading slashes are removed, so these stay on the API host
      expect(build("//www.example.com/foobar").to_s).to eq "https://us1.api.mailchimp.com/3.0/www.example.com/foobar"
      expect(build("///www.example.com/foobar").to_s).to eq "https://us1.api.mailchimp.com/3.0/www.example.com/foobar"
    end

    [
      "https://www.example.com/foobar",
      "http://us1.api.mailchimp.com/3.0/foobar",
      "https://us1.api.mailchimp.com:8443/3.0/foobar",
      "https://us2.api.mailchimp.com/3.0/foobar"
    ].each do |path|
      it "does not allow path #{path.inspect} leading to another host" do
        expect { build(path) }.to raise_error ArgumentError, "path must lead to #{url}"
      end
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
