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
        http_status: 403,
        http_response: http_response
      )
    end

    let(:http_body) { body.to_json }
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
