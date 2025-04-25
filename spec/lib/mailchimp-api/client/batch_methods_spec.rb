# frozen_string_literal: true

require "spec_helper"

RSpec.describe MailchimpAPI::Client::BatchMethods do
  let(:client) { MailchimpAPI::Client.new(api_key: "test-key-us1") }
  let(:path) { "test" }
  let(:query) { {a: 1} }
  let(:body) { {b: 2} }
  let(:headers) { {c: 3} }
  let(:operation_id) { "test_operation" }

  describe "batch request methods" do
    %i[get post put patch delete].each do |method|
      describe "#batch_#{method}_request" do
        it "creates batch request with correct parameters" do
          batch_request = client.public_send(
            :"batch_#{method}_request", path,
            query: query,
            body: body,
            headers: headers,
            operation_id: operation_id
          )

          expect(batch_request).to be_a(MailchimpAPI::BatchRequest)
          expect(batch_request.operation_id).to eq operation_id
          expect(batch_request.request.method).to eq method.to_s.upcase
          expect(batch_request.request.path).to include path
          expect(batch_request.request.query).to eq(a: "1")
          expect(batch_request.request.body).to eq('{"b":2}')
          expect(batch_request.request.headers).to include("c" => "3")
        end
      end
    end
  end

  describe "#batch" do
    let(:batch_requests) do
      [
        client.batch_get_request(path, query: query),
        client.batch_post_request(path, body: body)
      ]
    end

    before do
      allow(client).to receive(:post)
    end

    it "sends batch request with correct parameters" do
      client.batch(batch_requests, query: query)

      expect(client).to have_received(:post).with(
        "batches",
        query: query,
        body: {
          operations: batch_requests.map(&:operation)
        }
      )
    end

    context "when query is not provided" do
      it "sends batch request without query parameters" do
        client.batch(batch_requests)

        expect(client).to have_received(:post).with(
          "batches",
          query: nil,
          body: {
            operations: batch_requests.map(&:operation)
          }
        )
      end
    end
  end
end
