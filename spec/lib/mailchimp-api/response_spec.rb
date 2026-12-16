# frozen_string_literal: true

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

  before { allow(http_response).to receive(:[]).with("content-type").and_return("application/json") }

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
      expect(response.json_parse_error).to be_nil
    end

    context "with non-parsable body" do
      let(:response_body) { 123 }

      it "returns original http body" do
        expect(response.body).to eq(123)
        expect(response.json_parse_error).to be_nil
      end
    end

    context "with invalid JSON body" do
      let(:response_body) { "<html>oops</html>" }

      it "returns original http body and parse error" do
        expect(response.body).to equal response_body
        expect(response.json_parse_error).to be_a JSON::ParserError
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
      expect(response.json_parse_error).to be_nil
    end
  end

  describe "#inspect" do
    it "shows only status" do
      response.body # load body
      expect(response.inspect).to eq "#<MailchimpAPI::Response (200)>"
    end
  end
end
