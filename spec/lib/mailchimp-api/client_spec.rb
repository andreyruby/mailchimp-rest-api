# frozen_string_literal: true

RSpec.describe MailchimpAPI::Client do
  subject(:client) { described_class.new(**opts) }

  let(:opts) { {api_key: "APIKEY-us21"} }
  let(:config) { instance_double(MailchimpAPI::Config, retries: "RETRIES", http_opts: "HTTP_OPTS") }

  before do
    allow(MailchimpAPI::Config).to receive(:new)
      .with(retries: nil, http_opts: nil)
      .and_return(config)
  end

  describe "#new" do
    it "constructs client with provided params" do
      expect(client).to be_a described_class
      expect(client.instance_variable_get(:@api_key)).to eq "APIKEY-us21"
      expect(client.instance_variable_get(:@api_url)).to eq "https://us21.api.mailchimp.com/3.0/"
      expect(client.instance_variable_get(:@authorization_token)).to eq "Bearer APIKEY-us21"
      expect(client.instance_variable_get(:@config)).to equal config
    end

    it "uses data center after the last dash" do
      client = described_class.new(api_key: "test-key-us1")
      expect(client.instance_variable_get(:@api_url)).to eq "https://us1.api.mailchimp.com/3.0/"
    end

    [
      nil,
      "",
      "foobar",
      "key-",
      "-us1",
      "key-us",
      "key-1",
      "key-us1 ",
      "key-us1\nfoo",
      "key-us1.attacker.example#",
      "key-attacker.example?",
      "key-10.0.0.5:8443/a#",
      "key-us1/path",
      "key-us1@attacker.example",
      "junk key-us1 junk"
    ].each do |api_key|
      it "raises error for invalid api_key #{api_key.inspect}" do
        expect { described_class.new(api_key: api_key) }
          .to raise_error ArgumentError, "Invalid api_key"
      end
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
              http_method, path: "path", url: "https://us21.api.mailchimp.com/3.0/",
              query: "query", body: "body", headers: {"authorization" => "Bearer APIKEY-us21", "foo" => "bar"}
            )

          expect(MailchimpAPI::RequestExecutor).to have_received(:new)
            .with(request, http_opts: "HTTP_OPTS", retries: "RETRIES")

          expect(request_executor).to have_received(:call).with(no_args)
        end
      end
    end
  end

  describe "#inspect" do
    let(:config) { MailchimpAPI::Config.new }

    it "hides API key" do
      expect(client.inspect).to match %r{\A#<MailchimpAPI::Client https://\w+\.api\.mailchimp\.com/3\.0/>\z}
      expect(PP.pp(client, +"")).not_to include("APIKEY")
    end

    it "hides API key in errors" do
      stub_request(:get, %r{\.api\.mailchimp\.com/3\.0/lists\z}).to_return(status: 404)

      expect { client.get("lists") }.to raise_error(MailchimpAPI::Errors::NotFound) do |error|
        [error.inspect, PP.pp(error, +""), error.request.inspect, error.response.inspect].each do |printed|
          expect(printed).not_to include("APIKEY")
        end
      end
    end
  end
end
