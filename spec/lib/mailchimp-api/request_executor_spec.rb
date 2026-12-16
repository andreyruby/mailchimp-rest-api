# frozen_string_literal: true

require "zlib"

RSpec.describe MailchimpAPI::RequestExecutor do
  subject(:execute) { executer.call }

  let(:request) do
    instance_double(
      MailchimpAPI::Request,
      http_request: http_request,
      uri: URI("https://example.com"),
      path: path
    )
  end

  let(:executer) { described_class.new(request, http_opts: http_opts, retries: retries) }
  let(:http_request) { Net::HTTP::Get.new(uri) }
  let(:path) { "/foo/bar" }
  let(:uri) { URI.join("https://example.com", path) }

  let(:retries) { {enabled: retries_enabled, sleep: retries_sleep, count: retries_count} }
  let(:http_opts) { {} }
  let(:retries_enabled) { false }
  let(:retries_count) { 3 }
  let(:retries_sleep) { [0, 0.0001] }

  context "with success request" do
    before { stub_request(:get, uri).to_return(status: 200) }

    it "returns response" do
      expect(execute).to be_a MailchimpAPI::Response
    end
  end

  context "with non-JSON error body" do
    before do
      stub_request(:get, uri).to_return(status: 400, headers: {"content-type" => "text/html"}, body: "<html>oops</html>")
    end

    it "does not add body to error message by default" do
      expect { execute }.to raise_error(MailchimpAPI::Errors::BadRequest, "400 ")
    end

    it "adds body to error message when error_body_snippet_bytes is set" do
      executer = described_class.new(request, retries: retries, error_body_snippet_bytes: 6)

      expect { executer.call }
        .to raise_error(MailchimpAPI::Errors::BadRequest, %(400 \n  (content-type: text/html) "<html>"...))
    end
  end

  context "with network error happening during request" do
    let(:retries_enabled) { true }

    MailchimpAPI::NetworkErrorBuilder::ERRORS.each do |error_class|
      context "with #{error_class} error" do
        before do
          allow(Net::HTTP).to receive(:start).and_raise(error_class)
        end

        it "retries request" do
          expect { execute }.to raise_error MailchimpAPI::Errors::NetworkError
          expect(Net::HTTP).to have_received(:start).exactly(retries_count + 1).times
        end
      end
    end
  end

  context "with unknown error happening during request" do
    let(:retries_enabled) { true }
    let(:error) { StandardError.new }

    context "with unknown error" do
      before do
        allow(Net::HTTP).to receive(:start).and_raise(error)
      end

      it "raises this error" do
        expect { execute }.to raise_error error
      end
    end
  end

  context "with 429, 5** request error happening during request" do
    let(:retries_enabled) { true }

    {
      429 => MailchimpAPI::Errors::TooManyRequests,
      500 => MailchimpAPI::Errors::ServerError,
      502 => MailchimpAPI::Errors::ServerError,
      503 => MailchimpAPI::Errors::ServerError
    }.each do |code, error_class|
      context "with #{code} error" do
        before { stub_request(:get, uri).to_return(status: code) }

        it "retries request" do
          expect { execute }.to raise_error error_class
          expect(a_request(:get, uri)).to have_been_made.times(retries_count + 1)
        end
      end
    end
  end

  context "with 4xx errors (except 401 and 429)" do
    let(:retries_enabled) { true }

    {
      400 => MailchimpAPI::Errors::BadRequest,
      403 => MailchimpAPI::Errors::Forbidden,
      404 => MailchimpAPI::Errors::NotFound,
      405 => MailchimpAPI::Errors::MethodNotAllowed,
      422 => MailchimpAPI::Errors::UnprocessableEntity
    }.each do |code, error_class|
      context "with #{code} error" do
        before { stub_request(:get, uri).to_return(status: code) }

        it "raises error without retries" do
          expect { execute }.to raise_error error_class
          expect(a_request(:get, uri)).to have_been_made.times(1)
        end
      end
    end
  end

  context "with gzip-compressed response body (real Net::HTTP)" do
    let(:server) do
      RawHTTPServer.new(
        status: response_status,
        headers: {"content-type" => response_content_type, "content-encoding" => "gzip"},
        body: Zlib.gzip(response_json)
      )
    end

    let(:request) do
      MailchimpAPI::Request.new(
        Net::HTTP::Patch,
        url: server.url,
        path: "/lists/list_id/members/member_hash",
        body: {status: "subscribed"}
      )
    end

    let(:http_opts) { {use_ssl: false} }

    around do |example|
      WebMock.disable_net_connect!(allow_localhost: true)
      example.run
    ensure
      WebMock.disable_net_connect!
    end

    context "with 400 problem+json error" do
      let(:response_status) { "400 Bad Request" }
      let(:response_content_type) { "application/problem+json; charset=utf-8" }
      let(:response_json) do
        JSON.dump(
          type: "https://mailchimp.com/developer/marketing/docs/errors/",
          title: "Member In Compliance State",
          status: 400,
          detail: "The contact is in a compliance state and can't be resubscribed.",
          instance: "2f7a3c1e-0000-4000-8000-000000000000"
        )
      end

      it "decompresses the body and builds the error from it" do
        error = nil
        server.serve do
          execute
        rescue MailchimpAPI::Errors::BadRequest => e
          error = e
        end

        expect(error.error_title).to eq "Member In Compliance State"
        expect(error.error_detail).to eq "The contact is in a compliance state and can't be resubscribed."
        expect(error.error_status).to eq 400
        expect(error.error_instance).to eq "2f7a3c1e-0000-4000-8000-000000000000"
        expect(error.message).to eq "400 Bad Request\n  #{response_json}"
        expect(server.request_headers["accept-encoding"]).to include "gzip"
      end
    end

    context "with successful json response" do
      let(:response_status) { "200 OK" }
      let(:response_content_type) { "application/json; charset=utf-8" }
      let(:response_json) { JSON.dump(id: "member_hash", status: "subscribed") }

      it "decompresses and parses the body" do
        response = server.serve { execute }

        expect(response.body).to eq(id: "member_hash", status: "subscribed")
        expect(response.http_body).to eq response_json
        expect(response.http_headers).not_to have_key "content-encoding"
      end
    end
  end

  context "with response charset (real Net::HTTP)" do
    let(:server) do
      RawHTTPServer.new(status: response_status, headers: {"content-type" => content_type}, body: response_body)
    end

    let(:request) { MailchimpAPI::Request.new(Net::HTTP::Get, url: server.url, path: "/lists") }
    let(:http_opts) { {use_ssl: false} }
    let(:response_status) { "200 OK" }
    let(:content_type) { "application/json; charset=utf-8" }
    let(:response_body) { JSON.dump(name: "Café ☕") }

    around do |example|
      WebMock.disable_net_connect!(allow_localhost: true)
      example.run
    ensure
      WebMock.disable_net_connect!
    end

    it "returns body in response charset" do
      response = server.serve { execute }

      expect(response.http_body.encoding).to eq Encoding::UTF_8
      expect(response.http_body).to eq response_body
      expect(response.body).to eq(name: "Café ☕")
    end

    context "with error response" do
      let(:response_status) { "400 Bad Request" }
      let(:response_body) { JSON.dump(title: "Café", detail: "Ünïcödé ☕") }

      it "builds UTF-8 error message" do
        error = nil
        server.serve do
          execute
        rescue MailchimpAPI::Errors::BadRequest => e
          error = e
        end

        expect(error.error_detail).to eq "Ünïcödé ☕"
        expect(error.message).to eq "400 Bad Request\n  #{response_body}"
        expect(error.message.encoding).to eq Encoding::UTF_8
      end
    end

    context "without charset" do
      let(:content_type) { "application/json" }

      it "returns binary body" do
        response = server.serve { execute }

        expect(response.http_body.encoding).to eq Encoding::BINARY
        expect(response.body).to eq(name: "Café ☕")
      end
    end

    context "when response_body_encoding is turned off in http_opts" do
      let(:http_opts) { {use_ssl: false, response_body_encoding: false} }

      it "returns binary body" do
        response = server.serve { execute }

        expect(response.http_body.encoding).to eq Encoding::BINARY
      end
    end
  end
end
