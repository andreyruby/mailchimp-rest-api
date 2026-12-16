# frozen_string_literal: true

RSpec.describe MailchimpAPI::Request do
  subject(:request) { described_class.new(http_method, url: url, path: path, query: query, body: body, headers: headers) }

  let(:url) { "https://www.example.com" }
  let(:path) { "path" }
  let(:http_method) { Net::HTTP::Get }
  let(:query) { nil }
  let(:body) { nil }
  let(:headers) { nil }
  let(:config) { instance_double(MailchimpAPI::Config) }

  it "constructs http_request with default headers" do
    http_request = request.http_request
    expect(http_request).to be_a http_method
    expect(http_request.uri).to eq URI("https://www.example.com/path")
    expect(http_request["content-type"]).to eq "application/json"
  end

  it "accepts compressed responses and lets Net::HTTP decompress them" do
    http_request = request.http_request
    expect(http_request["accept-encoding"]).to eq "gzip;q=1.0,deflate;q=0.6,identity;q=0.3"
    expect(http_request.decode_content).to be true
  end

  context "with custom accept-encoding header" do
    let(:headers) { {"Accept-Encoding" => "identity"} }

    it "sends provided header and turns off decompression" do
      http_request = request.http_request
      expect(http_request["accept-encoding"]).to eq "identity"
      expect(http_request.decode_content).to be false
    end
  end

  context "with query parameters" do
    let(:query) { {one: 1, two: 2} }

    it "adds query parameters" do
      http_request = request.http_request
      expect(http_request.uri).to eq URI("https://www.example.com/path?one=1&two=2")
    end
  end

  context "with query parameters conflicting with path query parameters" do
    let(:path) { "path?one=old1&three=3" }
    let(:query) { {one: 1, two: 2} }

    it "merges query parameters" do
      http_request = request.http_request
      expect(http_request.uri).to eq URI("https://www.example.com/path?one=1&three=3&two=2")
    end
  end

  context "with custom headers" do
    let(:headers) do
      {:one => 1, "Authorization" => "AUTH", "Content-Type" => "multipart/form-data"}
    end

    it "adds provided headers" do
      http_request = request.http_request
      expect(http_request["authorization"]).to eq "AUTH"
      expect(http_request["content-type"]).to eq "multipart/form-data"
    end
  end

  context "with custom body" do
    let(:body) { {one: 1} }

    it "adds json body" do
      http_request = request.http_request
      expect(http_request.body).to eq '{"one":1}'
      expect(http_request["content-type"]).to eq "application/json"
    end
  end

  context "with x-http-method-override header" do
    let(:http_method) { Net::HTTP::Patch }
    let(:headers) { {"X-Http-Method-Override" => "PATCH"} }

    it "creates POST request" do
      http_request = request.http_request
      expect(http_request.class).to eq Net::HTTP::Post
      expect(http_request["x-http-method-override"]).to eq "PATCH"
    end
  end

  describe "#method" do
    context "with GET request" do
      let(:http_method) { Net::HTTP::Get }

      specify { expect(request.method).to eq "GET" }
    end

    context "with POST request" do
      let(:http_method) { Net::HTTP::Post }

      specify { expect(request.method).to eq "POST" }
    end

    context "with PUT request" do
      let(:http_method) { Net::HTTP::Put }

      specify { expect(request.method).to eq "PUT" }
    end

    context "with PATCH request" do
      let(:http_method) { Net::HTTP::Patch }

      specify { expect(request.method).to eq "PATCH" }
    end

    context "with DELETE request" do
      let(:http_method) { Net::HTTP::Delete }

      specify { expect(request.method).to eq "DELETE" }
    end
  end

  describe "#path" do
    let(:path) { "/foo/bar" }

    it "return path" do
      expect(request.path).to eq "/foo/bar"
    end
  end

  describe "#body" do
    let(:body) { {a: 1} }

    it "returns body string" do
      expect(request.body).to eq({a: 1}.to_json)
    end
  end

  describe "#inspect" do
    let(:path) { "/3.0/lists" }
    let(:query) { {query: "user@example.com"} }
    let(:body) { {email_address: "user@example.com"} }
    let(:headers) { {"authorization" => "Bearer SECRET-us21"} }

    it "shows method and path only" do
      expect(request.inspect).to eq "#<MailchimpAPI::Request GET /3.0/lists>"
    end

    it "hides API key and data in pretty print" do
      printed = PP.pp(request, +"")

      expect(printed).not_to include("SECRET")
      expect(printed).not_to include("user@example.com")
    end
  end
end
