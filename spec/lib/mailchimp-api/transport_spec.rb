# frozen_string_literal: true

require "zlib"

# Transport behaviour that WebMock stubs bypass: these specs send real
# Net::HTTP requests to RawHTTPServer on 127.0.0.1.
RSpec.describe MailchimpAPI::RequestExecutor, "#call" do
  subject(:execute) { described_class.new(request, http_opts: http_opts, retries: {enabled: false}).call }

  let(:server) do
    RawHTTPServer.new(
      status: response_status,
      headers: response_headers,
      body: response_body,
      chunked: chunked,
      delay: delay
    )
  end

  let(:request) { MailchimpAPI::Request.new(Net::HTTP::Get, url: server.url, path: "/lists") }
  let(:http_opts) { {use_ssl: false} }
  let(:response_status) { "200 OK" }
  let(:response_headers) { {"content-type" => "application/json; charset=utf-8"} }
  let(:json) { JSON.dump(lists: [{id: "list_1", name: "Newsletter"}], total_items: 1) }
  let(:response_body) { json }
  let(:chunked) { false }
  let(:delay) { nil }

  around do |example|
    WebMock.disable_net_connect!(allow_localhost: true)
    example.run
  ensure
    WebMock.disable_net_connect!
  end

  def expected_body
    {lists: [{id: "list_1", name: "Newsletter"}], total_items: 1}
  end

  context "with chunked body" do
    let(:chunked) { true }

    it "reads all chunks" do
      response = server.serve { execute }

      expect(response.body).to eq expected_body
    end
  end

  context "with chunked gzip body" do
    let(:chunked) { true }
    let(:response_headers) { super().merge("content-encoding" => "gzip") }
    let(:response_body) { Zlib.gzip(json) }

    it "reads and decompresses all chunks" do
      response = server.serve { execute }

      expect(response.body).to eq expected_body
      expect(response.http_headers).not_to have_key "content-encoding"
    end
  end

  context "with chunked gzip error body" do
    let(:chunked) { true }
    let(:response_status) { "404 Not Found" }
    let(:response_headers) do
      {"content-type" => "application/problem+json; charset=utf-8", "content-encoding" => "gzip"}
    end
    let(:response_body) do
      Zlib.gzip(JSON.dump(title: "Resource Not Found", status: 404, detail: "The requested resource could not be found."))
    end

    it "builds error from decompressed body" do
      error = nil
      server.serve do
        execute
      rescue MailchimpAPI::Errors::NotFound => e
        error = e
      end

      expect(error.error_title).to eq "Resource Not Found"
      expect(error.error_status).to eq 404
      expect(error.error_detail).to eq "The requested resource could not be found."
    end
  end

  context "with deflate body" do
    let(:response_headers) { super().merge("content-encoding" => "deflate") }
    let(:response_body) { Zlib::Deflate.deflate(json) }

    it "decompresses body" do
      response = server.serve { execute }

      expect(response.body).to eq expected_body
    end
  end

  context "when server answers after read_timeout" do
    let(:http_opts) { {use_ssl: false, read_timeout: 0.1} }
    let(:delay) { 0.5 }

    it "raises NetworkError with Net::ReadTimeout" do
      error = nil
      server.serve do
        execute
      rescue MailchimpAPI::Errors::NetworkError => e
        error = e
      end

      expect(error.error_title).to eq "Net::ReadTimeout"
      expect(error.response).to be_nil
    end
  end
end
