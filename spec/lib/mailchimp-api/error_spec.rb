# frozen_string_literal: true

RSpec.describe MailchimpAPI::Error do
  let(:request) { instance_double(MailchimpAPI::Request, http_request: http_request) }
  let(:http_request) { instance_double(Net::HTTPRequest) }

  describe MailchimpAPI::Errors::FailedRequest do
    let(:response) do
      instance_double(
        MailchimpAPI::Response,
        body: body,
        http_body: http_body,
        http_headers: http_headers,
        http_status: 403,
        http_response: http_response
      )
    end

    let(:http_body) { body.to_json }
    let(:http_headers) { {"content-type" => "application/json"} }
    let(:http_response) { Net::HTTPForbidden.allocate }

    context "when body is a Hash with error details" do
      let(:body) do
        {
          type: "TYPE",
          title: "TITLE",
          status: "STATUS",
          detail: "DETAIL",
          errors: "ERRORS",
          instance: "INSTANCE"
        }
      end

      it "sets correct attributes" do
        error = described_class.new("ERROR MESSAGE", response: response, request: request)

        expect(error.message).to eq <<~ERROR.strip
          ERROR MESSAGE
            #{http_body}
        ERROR

        expect(error.request).to equal request
        expect(error.response).to equal response

        expect(error.error_type).to eq "TYPE"
        expect(error.error_title).to eq "TITLE"
        expect(error.error_status).to eq "STATUS"
        expect(error.error_detail).to eq "DETAIL"
        expect(error.error_fields).to eq "ERRORS"
        expect(error.error_instance).to eq "INSTANCE"
      end
    end

    context "when body is a Hash with no error details" do
      let(:http_body) { body.to_json }
      let(:body) { {foo: "bar"} }

      it "sets correct attributes" do
        error = described_class.new("ERROR MESSAGE", response: response, request: request)

        expect(error.message).to eq <<~ERROR.strip
          ERROR MESSAGE
            #{http_body}
        ERROR

        expect(error.request).to equal request
        expect(error.response).to equal response

        expect(error.error_type).to be_nil
        expect(error.error_title).to eq "Net::HTTPForbidden"
        expect(error.error_status).to eq 403
        expect(error.error_detail).to be_nil
        expect(error.error_fields).to be_nil
        expect(error.error_instance).to be_nil
      end
    end

    context "when body is nil" do
      let(:body) { nil }
      let(:http_body) { nil }

      it "sets correct attributes" do
        error = described_class.new("ERROR MESSAGE", response: response, request: request)

        expect(error.message).to eq "ERROR MESSAGE"
        expect(error.request).to equal request
        expect(error.response).to equal response

        expect(error.error_type).to be_nil
        expect(error.error_title).to eq "Net::HTTPForbidden"
        expect(error.error_status).to eq 403
        expect(error.error_detail).to be_nil
        expect(error.error_fields).to be_nil
        expect(error.error_instance).to be_nil
      end
    end

    context "when body is not a JSON object" do
      let(:body) { http_body }
      let(:http_body) { "<html><body>Bad Gateway</body></html>" }
      let(:http_headers) { {"content-type" => "text/html"} }

      it "does not add body to message by default" do
        error = described_class.new("ERROR MESSAGE", response: response, request: request)

        expect(error.message).to eq "ERROR MESSAGE"
        expect(error.error_title).to eq "Net::HTTPForbidden"
        expect(error.error_detail).to be_nil
      end

      it "does not add body to message when body_snippet_bytes is 0" do
        error = described_class.new("ERROR MESSAGE", response: response, request: request, body_snippet_bytes: 0)

        expect(error.message).to eq "ERROR MESSAGE"
      end

      it "adds content type and inspected body to message when body_snippet_bytes is set" do
        error = described_class.new("ERROR MESSAGE", response: response, request: request, body_snippet_bytes: 500)

        expect(error.message).to eq "ERROR MESSAGE\n  (content-type: text/html) #{http_body.inspect}"
      end
    end

    context "when body is compressed bytes" do
      let(:body) { http_body }
      let(:http_body) { "\x1F\x8B\b\x00binary".b }
      let(:http_headers) { {"content-type" => "application/problem+json", "content-encoding" => "gzip"} }

      it "adds content type, encoding and escaped bytes to message" do
        error = described_class.new("ERROR MESSAGE", response: response, request: request, body_snippet_bytes: 500)

        expect(error.message).to eq <<~'ERROR'.strip
          ERROR MESSAGE
            (content-type: application/problem+json, content-encoding: gzip) "\x1F\x8B\b\x00binary"
        ERROR
      end
    end

    context "when body is longer than body_snippet_bytes and has no content type" do
      let(:body) { http_body }
      let(:http_body) { "a" * 11 }
      let(:http_headers) { {} }

      it "truncates body in message" do
        error = described_class.new("ERROR MESSAGE", response: response, request: request, body_snippet_bytes: 10)

        expect(error.message).to eq "ERROR MESSAGE\n  \"#{"a" * 10}\"..."
      end
    end

    context "when body is empty and body_snippet_bytes is set" do
      let(:body) { http_body }
      let(:http_body) { "" }

      it "does not add body to message" do
        error = described_class.new("ERROR MESSAGE", response: response, request: request, body_snippet_bytes: 10)

        expect(error.message).to eq "ERROR MESSAGE"
      end
    end
  end

  describe MailchimpAPI::Errors::NetworkError do
    it "has message and detailed message" do
      original_error = StandardError.new("message")
      error = described_class.new("ERROR MESSAGE", request: request, error: original_error)

      expect(error.message).to eq "ERROR MESSAGE"
      expect(error.request).to equal request
      expect(error.response).to be_nil

      expect(error.error_type).to be_nil
      expect(error.error_title).to eq "StandardError"
      expect(error.error_detail).to eq "message"
      expect(error.error_status).to be_nil
      expect(error.error_fields).to be_nil
      expect(error.error_instance).to be_nil
    end
  end
end
