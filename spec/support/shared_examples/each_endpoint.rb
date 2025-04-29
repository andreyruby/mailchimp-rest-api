# frozen_string_literal: true

RSpec.shared_examples "each_endpoint" do |collection_name:, path_args: {}|
  let(:query) { {count: 2} }
  let(:body) { nil }
  let(:headers) { nil }

  describe "#{described_class}#each" do
    let(:client) { instance_double(MailchimpAPI::Client) }
    let(:resource) { described_class.new(client) }

    let(:body1) { {collection_name => %w[item1 item2], :total_items => 3} }
    let(:body2) { {collection_name => %w[item3], :total_items => 3} }

    let(:response1) { instance_double(MailchimpAPI::Response, body: body1) }
    let(:response2) { instance_double(MailchimpAPI::Response, body: body2) }

    before do
      allow(resource).to receive(:list).and_return(response1, response2)
    end

    it "iterates over each response item" do
      expect { |block| resource.each(*path_args.values, query: query, body: body, headers: headers, &block) }
        .to yield_successive_args("item1", "item2", "item3")
    end

    it "returns enumerator when no block provided" do
      enum = resource.each(*path_args.values, query: query, body: body, headers: headers)
      expect(enum).to be_an Enumerator
      expect(enum.to_a).to eq %w[item1 item2 item3]
    end
  end

  describe "#{described_class}.each" do
    let(:resource) { described_class }

    let(:body1) { {collection_name => %w[item1 item2], :total_items => 3} }
    let(:body2) { {collection_name => %w[item3], :total_items => 3} }

    let(:response1) { instance_double(MailchimpAPI::Response, body: body1) }
    let(:response2) { instance_double(MailchimpAPI::Response, body: body2) }

    before do
      allow(resource).to receive(:list).and_return(response1, response2)
    end

    it "iterates over each response item" do
      expect { |block| resource.each(*path_args.values, query: query, body: body, headers: headers, &block) }
        .to yield_successive_args("item1", "item2", "item3")
    end

    it "returns enumerator when no block provided" do
      enum = resource.each(*path_args.values, query: query, body: body, headers: headers)
      expect(enum).to be_an Enumerator
      expect(enum.to_a).to eq %w[item1 item2 item3]
    end
  end
end
