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

  if path_args.except(:email).any?
    describe "#{described_class}##{api_method} with invalid IDs" do
      let(:client) { instance_double(MailchimpAPI::Client, http_method => "RESPONSE") }
      let(:resource) { described_class.new(client) }

      path_args.except(:email).each_key do |invalid_arg|
        it "raises error for invalid #{invalid_arg}" do
          args = path_args.merge(invalid_arg => "../x?y#z")

          expect { resource.public_send(api_method, *args.values) }
            .to raise_error ArgumentError, /\AInvalid ID "\.\.\/x\?y#z": must be (hexadecimal|numeric)\z/
          expect(client).not_to have_received(http_method)
        end

        if %i[segment_id field_id].include?(invalid_arg) # field_id: merge field ID
          it "validates #{invalid_arg} as numeric ID" do
            args = path_args.merge(invalid_arg => "abc")

            expect { resource.public_send(api_method, *args.values) }
              .to raise_error ArgumentError, 'Invalid ID "abc": must be numeric'
          end
        else
          it "validates #{invalid_arg} as hexadecimal ID" do
            args = path_args.merge(invalid_arg => "abc")

            expect(resource.public_send(api_method, *args.values)).to eq "RESPONSE"
          end
        end
      end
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
