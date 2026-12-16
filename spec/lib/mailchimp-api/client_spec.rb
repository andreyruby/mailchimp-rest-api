# frozen_string_literal: true

RSpec.describe MailchimpAPI::Client do
  subject(:client) { described_class.new(**opts) }

  let(:opts) { {api_key: "APIKEY-DC"} }
  let(:config) do
    instance_double(MailchimpAPI::Config, retries: "RETRIES", http_opts: "HTTP_OPTS", error_body_snippet_bytes: "BYTES")
  end

  before do
    allow(MailchimpAPI::Config).to receive(:new)
      .with(retries: nil, http_opts: nil, error_body_snippet_bytes: nil)
      .and_return(config)
  end

  describe "#new" do
    it "constructs client with provided params" do
      expect(client).to be_a described_class
      expect(client.instance_variable_get(:@api_key)).to eq "APIKEY-DC"
      expect(client.instance_variable_get(:@api_url)).to eq "https://DC.api.mailchimp.com/3.0/"
      expect(client.instance_variable_get(:@authorization_token)).to eq "Bearer APIKEY-DC"
      expect(client.instance_variable_get(:@config)).to equal config
    end

    it "shows error if api key has invalid format" do
      expect { described_class.new(api_key: "foobar") }
        .to raise_error ArgumentError, "Invalid api_key"
    end
  end

  describe "http methods" do
    let(:request) { instance_double(MailchimpAPI::Request) }
    let(:request_executor) { instance_double(MailchimpAPI::RequestExecutor, call: "RESPONSE") }

    before do
      allow(MailchimpAPI::Request).to receive(:new).and_return(request)
      allow(MailchimpAPI::RequestExecutor).to receive(:new).and_return(request_executor)
    end

    {
      get: Net::HTTP::Get,
      post: Net::HTTP::Post,
      put: Net::HTTP::Put,
      patch: Net::HTTP::Patch,
      delete: Net::HTTP::Delete
    }.each do |method_name, http_method|
      describe "##{method_name}" do
        it "constructs and executes request" do
          expect(client.public_send(method_name, "path", query: "query", body: "body", headers: {"foo" => "bar"}))
            .to eq "RESPONSE"

          expect(MailchimpAPI::Request).to have_received(:new)
            .with(
              http_method, path: "path", url: "https://DC.api.mailchimp.com/3.0/",
              query: "query", body: "body", headers: {"authorization" => "Bearer APIKEY-DC", "foo" => "bar"}
            )

          expect(MailchimpAPI::RequestExecutor).to have_received(:new)
            .with(request, http_opts: "HTTP_OPTS", retries: "RETRIES", error_body_snippet_bytes: "BYTES")

          expect(request_executor).to have_received(:call).with(no_args)
        end
      end
    end
  end
end
