# frozen_string_literal: true

# :nocov:
# Live smoke test against the real Mailchimp API. Excluded unless
# MAILCHIMP_LIVE_TEST_API_KEY is set (see spec_helper):
#
#   MAILCHIMP_LIVE_TEST_API_KEY=<key>-<dc> bundle exec rspec spec/live
#
# Errors are triggered with Mailchimp's documented X-Trigger-Error header,
# so no audience data is read or changed.
RSpec.describe MailchimpAPI::Client, :live do
  subject(:client) do
    described_class.new(api_key: ENV.fetch("MAILCHIMP_LIVE_TEST_API_KEY"), retries: {enabled: false})
  end

  around do |example|
    WebMock.allow_net_connect!
    example.run
  ensure
    WebMock.disable_net_connect!
  end

  it "pings the API" do
    response = client.get("/ping")

    expect(response.body).to include(:health_status)
  end

  {
    "BadRequest" => [MailchimpAPI::Errors::BadRequest, 400],
    "ResourceNotFound" => [MailchimpAPI::Errors::NotFound, 404]
  }.each do |trigger, (error_class, status)|
    it "builds #{error_class} from Mailchimp's #{trigger} error body" do
      error = nil
      begin
        client.get("/ping", headers: {"X-Trigger-Error" => trigger})
      rescue error_class => e
        error = e
      end

      expect(error).to be_a error_class
      expect(error.error_status).to eq status
      expect(error.error_title).to be_a(String)
      expect(error.error_title).not_to start_with("Net::HTTP") # i.e. taken from the JSON body
      expect(error.error_detail).to be_a(String)
    end
  end
end
# :nocov:
