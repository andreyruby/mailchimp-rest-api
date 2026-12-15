# frozen_string_literal: true

require "zlib"

RSpec.describe MailchimpAPI::Response do
  subject(:response) { described_class.new(http_response, request: request) }

  let(:http_response) do
    instance_double(
      Net::HTTPResponse,
      code: "200",
      body: response_body,
      each_header: each_header
    )
  end

  let(:response_body) { '{"foo":"bar"}' }
  let(:each_header) { {a: 1, b: 2}.each }
  let(:request) { instance_double(MailchimpAPI::Request) }

  before do
    allow(http_response).to receive(:[]).with("content-type").and_return("application/json")
    allow(http_response).to receive(:[]).with("content-encoding").and_return(nil)
  end

  context "with json response" do
    it "returns correct data" do
      expect(response.request).to equal request
      expect(response.http_headers).to eq(a: 1, b: 2)
      expect(response.http_response).to equal http_response
      expect(response.http_status).to equal 200
      expect(response.http_body).to equal response_body
      expect(response.body).to eq(foo: "bar")
      expect(response[:foo]).to eq "bar"
      expect(response.fetch(:foo)).to eq "bar"
    end

    context "with non-parsable body" do
      let(:response_body) { 123 }

      it "returns original http body" do
        expect(response.body).to eq(123)
      end
    end
  end

  context "with non-json response" do
    before { allow(http_response).to receive(:[]).with("content-type").and_return("text/html") }

    it "returns correct data" do
      expect(response.request).to equal request
      expect(response.http_headers).to eq(a: 1, b: 2)
      expect(response.http_response).to equal http_response
      expect(response.http_status).to equal 200
      expect(response.http_body).to equal response_body
      expect(response.body).to eq(response_body)
      expect(response[:foo]).to be_nil
      expect { response.fetch(:foo) }.to raise_error KeyError
    end
  end

  context "with gzip-encoded body left compressed by Net::HTTP" do
    let(:json) { '{"title":"Member In Compliance State","status":400}' }
    let(:response_body) { Zlib.gzip(json) }
    let(:each_header) do
      {
        "content-type" => "application/problem+json; charset=utf-8",
        "content-encoding" => "gzip",
        "content-length" => response_body.bytesize.to_s
      }.each
    end

    before { allow(http_response).to receive(:[]).with("content-encoding").and_return("gzip") }

    it "decompresses body and updates headers" do
      expect(response.http_body).to eq json
      expect(response.body).to eq(title: "Member In Compliance State", status: 400)
      expect(response.http_headers).to eq(
        "content-type" => "application/problem+json; charset=utf-8",
        "content-length" => json.bytesize.to_s
      )
    end

    context "without content-length header" do
      let(:each_header) { {"content-encoding" => "gzip", "transfer-encoding" => "chunked"}.each }

      it "does not add content-length" do
        expect(response.http_headers).to eq("transfer-encoding" => "chunked")
      end
    end

    context "when body is empty" do
      let(:response_body) { "" }

      it "returns original body and headers" do
        expect(response.http_body).to equal response_body
        expect(response.http_headers).to include("content-encoding" => "gzip")
      end
    end

    context "when body is not valid gzip" do
      let(:response_body) { "not gzip" }

      it "returns original body and headers" do
        expect(response.http_body).to equal response_body
        expect(response.http_headers).to include("content-encoding" => "gzip")
      end
    end
  end

  describe "#inspect" do
    it "shows only status" do
      response.body # load body
      expect(response.inspect).to eq "#<MailchimpAPI::Response (200)>"
    end
  end
end
