# frozen_string_literal: true

RSpec.describe MailchimpAPI::FailedRequestErrorBuilder do
  let(:data) do
    [
      [Net::HTTPBadRequest, MailchimpAPI::Errors::BadRequest].freeze,                     # 400
      [Net::HTTPUnauthorized, MailchimpAPI::Errors::Unauthorized].freeze,                 # 401
      [Net::HTTPForbidden, MailchimpAPI::Errors::Forbidden].freeze,                       # 403
      [Net::HTTPNotFound, MailchimpAPI::Errors::NotFound].freeze,                         # 404
      [Net::HTTPMethodNotAllowed, MailchimpAPI::Errors::MethodNotAllowed].freeze,         # 405
      [Net::HTTPRequestURITooLong, MailchimpAPI::Errors::RequestURITooLong].freeze,       # 414
      [Net::HTTPUnprocessableEntity, MailchimpAPI::Errors::UnprocessableEntity].freeze,   # 422
      [Net::HTTPUpgradeRequired, MailchimpAPI::Errors::UpgradeRequired].freeze,           # 422
      [Net::HTTPTooManyRequests, MailchimpAPI::Errors::TooManyRequests].freeze,           # 429
      [Net::HTTPServerError, MailchimpAPI::Errors::ServerError].freeze                    # 5xx
    ].freeze
  end

  let(:request) { "REQUEST" }
  let(:failed_request_error) { "ERROR" }

  before { allow(MailchimpAPI::Errors::FailedRequest).to receive(:new).and_return(failed_request_error) }

  def build_http_response(response_class)
    http_response = response_class.allocate
    allow(http_response).to receive_messages(code: "CODE", message: "MESSAGE")
    http_response
  end

  it "converts response to error" do
    data.each do |response_class, error_class|
      http_response = build_http_response(response_class)
      response = MailchimpAPI::Response.new(http_response, request: request)

      expect(described_class.call(response: response, request: request)).to equal failed_request_error
      expect(MailchimpAPI::Errors::FailedRequest).to have_received(:new)
        .with("CODE MESSAGE", request: request, response: response, body_snippet_bytes: nil)
    end
  end

  it "converts unknown http response to error" do
    unknown_http_response_class = Net::HTTPRequestTimeOut # 408
    http_response = build_http_response(unknown_http_response_class)
    response = MailchimpAPI::Response.new(http_response, request: request)

    expect(described_class.call(response: response, request: request)).to equal failed_request_error
    expect(MailchimpAPI::Errors::FailedRequest).to have_received(:new)
      .with("CODE MESSAGE", request: request, response: response, body_snippet_bytes: nil)
  end

  it "passes error_body_snippet_bytes to error" do
    http_response = build_http_response(Net::HTTPBadRequest)
    response = MailchimpAPI::Response.new(http_response, request: request)

    described_class.call(response: response, request: request, error_body_snippet_bytes: 100)
    expect(MailchimpAPI::Errors::FailedRequest).to have_received(:new)
      .with("CODE MESSAGE", request: request, response: response, body_snippet_bytes: 100)
  end
end
