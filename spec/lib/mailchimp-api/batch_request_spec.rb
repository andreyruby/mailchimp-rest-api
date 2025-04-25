# frozen_string_literal: true

require "spec_helper"

RSpec.describe MailchimpAPI::BatchRequest do
  let(:path) { "/#{MailchimpAPI::API_VERSION}/test" }
  let(:query) { {a: 1} }
  let(:body) { JSON.dump({b: 2}) }
  let(:operation_id) { "test_operation" }

  let(:request) do
    instance_double(
      MailchimpAPI::Request,
      method: "GET",
      path: path,
      query: query,
      body: body
    )
  end

  describe "#initialize" do
    it "sets request and operation_id" do
      batch_request = described_class.new(request, operation_id: operation_id)

      expect(batch_request.request).to eq request
      expect(batch_request.operation_id).to eq operation_id
    end

    context "when operation_id is not provided" do
      it "sets operation_id to nil" do
        batch_request = described_class.new(request)

        expect(batch_request.operation_id).to be_nil
      end
    end
  end

  describe "#operation" do
    let(:batch_request) { described_class.new(request, operation_id: operation_id) }

    it "returns operation hash with correct structure" do
      operation = batch_request.operation

      expect(operation).to eq(
        method: "GET",
        path: "/test",
        operation_id: operation_id,
        body: body,
        params: query
      )
    end

    context "when request has no query" do
      let(:request) do
        instance_double(
          MailchimpAPI::Request,
          method: "GET",
          path: path,
          query: {},
          body: body
        )
      end

      it "returns operation hash without params" do
        operation = batch_request.operation

        expect(operation).to eq(
          method: "GET",
          path: "/test",
          operation_id: operation_id,
          body: body
        )
      end
    end

    context "when request has no body" do
      let(:request) do
        instance_double(
          MailchimpAPI::Request,
          method: "GET",
          path: path,
          query: query,
          body: nil
        )
      end

      it "returns operation hash without body" do
        operation = batch_request.operation

        expect(operation).to eq(
          method: "GET",
          path: "/test",
          operation_id: operation_id,
          params: query
        )
      end
    end

    context "when operation_id is not provided" do
      let(:batch_request) { described_class.new(request) }

      it "returns operation hash without operation_id" do
        operation = batch_request.operation

        expect(operation).to eq(
          method: "GET",
          path: "/test",
          body: body,
          params: query
        )
      end
    end
  end
end
