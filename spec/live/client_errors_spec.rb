# frozen_string_literal: true

# :nocov:
# Live smoke test against the real Mailchimp API. Excluded unless
# MAILCHIMP_LIVE_TEST_API_KEY is set (see spec_helper):
#
#   MAILCHIMP_LIVE_TEST_API_KEY=<key>-<dc> bundle exec rspec spec/live
#
# Errors come from read-only requests: an invalid API key (401) and a
# missing audience (404). No audience data is read or changed.
RSpec.describe MailchimpAPI::Client, :live do
  subject(:client) { described_class.new(api_key: api_key, retries: {enabled: false}) }

  let(:api_key) { ENV.fetch("MAILCHIMP_LIVE_TEST_API_KEY") }

  around do |example|
    WebMock.allow_net_connect!
    example.run
  ensure
    WebMock.disable_net_connect!
  end

  def expect_error_from_json_body(error_class, status)
    expect { yield }.to raise_error(error_class) do |error|
      expect(error.error_status).to eq status
      expect(error.error_type).to be_a(String)
      expect(error.error_title).to be_a(String)
      expect(error.error_title).not_to start_with("Net::HTTP") # i.e. taken from the JSON body
      expect(error.error_detail).to be_a(String)
    end
  end

  it "pings the API" do
    response = client.get("/ping")

    expect(response.body).to include(:health_status)
  end

  it "builds MailchimpAPI::Errors::Unauthorized for an invalid API key" do
    dc = api_key.split("-").last
    invalid_client = described_class.new(api_key: "invalidkey-#{dc}", retries: {enabled: false})

    expect_error_from_json_body(MailchimpAPI::Errors::Unauthorized, 401) { invalid_client.get("/ping") }
  end

  it "builds MailchimpAPI::Errors::NotFound for a missing audience" do
    expect_error_from_json_body(MailchimpAPI::Errors::NotFound, 404) do
      client.get("/lists/mailchimp-rest-api-live-spec-missing")
    end
  end
end
# :nocov:
