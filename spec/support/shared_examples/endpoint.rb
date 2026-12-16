# frozen_string_literal: true

RSpec.shared_examples "endpoint" do |http_method:, path:, api_method:, path_args: {}|
  let(:expected_path) do
    injected_args = path_args.dup
    injected_args[:subscriber_hash] = Digest::MD5.hexdigest(path_args[:email].downcase) if path_args.key?(:email)
    format(path, injected_args)
  end

  let(:query) { {a: 1} }
  let(:body) { {b: 2} }
  let(:headers) { {c: 3} }

  describe "#{described_class}##{api_method}" do
    let(:client) { instance_double(MailchimpAPI::Client, http_method => "RESPONSE") }
    let(:resource) { described_class.new(client) }

    it "calls client with correct args" do
      response = resource.public_send(api_method, *path_args.values, query: query, body: body, headers: headers)
      expect(response).to eq "RESPONSE"

      expect(client).to have_received(http_method)
        .with(expected_path, query: hash_including(query), body: hash_including(body), headers: hash_including(headers))
    end
  end

  describe "#{described_class}##{api_method} with unsafe IDs" do
    let(:client) { instance_double(MailchimpAPI::Client, http_method => "RESPONSE") }
    let(:resource) { described_class.new(client) }
    let(:unsafe_args) { path_args.to_h { |name, value| [name, (name == :email) ? value : "../x?y#z"] } }

    let(:expected_unsafe_path) do
      injected_args = unsafe_args.transform_values { "..%2Fx%3Fy%23z" }
      injected_args[:subscriber_hash] = Digest::MD5.hexdigest(path_args[:email].downcase) if path_args.key?(:email)
      format(path, injected_args)
    end

    it "escapes IDs in path" do
      resource.public_send(api_method, *unsafe_args.values)

      expect(client).to have_received(http_method)
        .with(expected_unsafe_path, query: nil, body: nil, headers: nil)
    end
  end

  describe "#{described_class}.#{api_method}" do
    let(:resource) { described_class }
    let(:client) { instance_double(MailchimpAPI::Client, http_method => "RESPONSE") }

    before { MailchimpAPI.client = client }
    after { MailchimpAPI.client = nil }

    it "calls client with correct args" do
      response = resource.public_send(api_method, *path_args.values, query: query, body: body, headers: headers)
      expect(response).to eq "RESPONSE"

      expect(client).to have_received(http_method)
        .with(expected_path, query: hash_including(query), body: hash_including(body), headers: hash_including(headers))
    end
  end
end
