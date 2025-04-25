# frozen_string_literal: true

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
end
