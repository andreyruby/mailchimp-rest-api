# frozen_string_literal: true

require "spec_helper"

RSpec.describe MailchimpAPI::Client::PaginationMethods do
  let(:client) { MailchimpAPI::Client.new(api_key: "test-key") }
  let(:path) { "/test" }
  let(:headers) { {"authorization" => "Bearer test-key"} }

  describe "#next_page" do
    let(:response) do
      instance_double(
        MailchimpAPI::Response,
        body: {total_items: 30},
        request: instance_double(
          MailchimpAPI::Request,
          path: path,
          query: query,
          body: nil,
          headers: headers
        )
      )
    end

    context "when on first page" do
      let(:query) { {} }

      it "returns next page response" do
        allow(client).to receive(:get)
          .with(path, query: {count: 10, offset: 10}, body: nil, headers: headers)
          .and_return("next_page_response")

        result = client.next_page(response)
        expect(result).to eq "next_page_response"
      end
    end

    context "when on last page" do
      let(:query) { {count: 10, offset: 20} }

      it "returns nil" do
        result = client.next_page(response)
        expect(result).to be_nil
      end
    end

    context "when total_items is missing" do
      let(:response) do
        instance_double(
          MailchimpAPI::Response,
          body: {},
          request: instance_double(
            MailchimpAPI::Request,
            path: path,
            query: query,
            body: nil,
            headers: headers
          )
        )
      end
      let(:query) { {count: 10, offset: 0} }

      it "raises an error" do
        expect { client.next_page(response) }
          .to raise_error(MailchimpAPI::Error, "Please ensure `total_items` field is not excluded from response")
      end
    end
  end

  describe "#each_page" do
    let(:response) do
      instance_double(
        MailchimpAPI::Response,
        body: {total_items: 30},
        request: instance_double(
          MailchimpAPI::Request,
          path: path,
          query: {count: 10, offset: 0},
          body: nil,
          headers: headers
        )
      )
    end

    context "when block is given" do
      it "yields each page" do
        allow(client).to receive(:next_page)
          .and_return("page2", "page3", nil)

        pages = []
        client.each_page(response) { |page| pages << page }

        expect(pages).to eq [response, "page2", "page3"]
      end
    end

    context "when block is not given" do
      it "returns an enumerator" do
        enumerator = client.each_page(response)
        expect(enumerator).to be_a(Enumerator)
      end
    end
  end

  describe "#each_page_item" do
    let(:response) do
      instance_double(
        MailchimpAPI::Response,
        body: {total_items: 30, items: ["item1", "item2"]},
        request: instance_double(
          MailchimpAPI::Request,
          path: path,
          query: {count: 10, offset: 0},
          body: nil,
          headers: headers
        )
      )
    end

    context "when block is given" do
      it "yields each item from each page" do
        next_response = instance_double(
          MailchimpAPI::Response,
          body: {total_items: 30, items: ["item3", "item4"]},
          request: instance_double(
            MailchimpAPI::Request,
            path: path,
            query: {count: 10, offset: 10},
            body: nil,
            headers: headers
          )
        )

        allow(client).to receive(:next_page)
          .and_return(next_response, nil)

        items = []
        client.each_page_item(response, items: :items) { |item| items << item }

        expect(items).to eq ["item1", "item2", "item3", "item4"]
      end
    end

    context "when block is not given" do
      it "returns an enumerator" do
        enumerator = client.each_page_item(response, items: :items)
        expect(enumerator).to be_a(Enumerator)
      end
    end
  end
end
