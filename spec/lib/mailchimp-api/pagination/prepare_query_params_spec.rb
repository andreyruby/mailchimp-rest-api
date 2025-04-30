# frozen_string_literal: true

require "spec_helper"

RSpec.describe MailchimpAPI::Pagination::PrepareQueryParams do
  describe ".call" do
    let(:items_field) { "members" }

    context "when query is nil" do
      it "returns default query with required fields" do
        result = described_class.call(nil, items_field: items_field)

        expect(result).to eq(
          offset: 0,
          count: 1000,
          fields: "members,total_items"
        )
      end
    end

    context "when query has string keys" do
      it "converts keys to symbols" do
        result = described_class.call({"offset" => 10, "count" => 20}, items_field: items_field)

        expect(result).to eq(
          offset: 10,
          count: 20,
          fields: "members,total_items"
        )
      end
    end

    context "when offset is provided" do
      it "converts offset to integer" do
        result = described_class.call({offset: "10"}, items_field: items_field)

        expect(result[:offset]).to eq 10
      end
    end

    context "when count is provided" do
      it "converts count to integer" do
        result = described_class.call({count: "20"}, items_field: items_field)

        expect(result[:count]).to eq 20
      end

      context "when count is 0" do
        it "sets count to 1000" do
          result = described_class.call({count: 0}, items_field: items_field)

          expect(result[:count]).to eq 1000
        end
      end
    end

    context "when fields are provided" do
      it "ensures items_field and total_items are included" do
        result = described_class.call({fields: "name,email"}, items_field: items_field)

        expect(result[:fields]).to eq "name,email,members,total_items"
      end

      it "removes duplicates" do
        result = described_class.call({fields: "members,total_items,name"}, items_field: items_field)

        expect(result[:fields]).to eq "members,total_items,name"
      end

      it "does not add items_field if items_field.subresource requested" do
        result = described_class.call({fields: "members.id,total_items"}, items_field: items_field)

        expect(result[:fields]).to eq "members.id,total_items"
      end
    end

    context "when excluded_fields are provided" do
      it "removes items_field and total_items from excluded_fields" do
        result = described_class.call(
          {excluded_fields: "name,members,total_items,email"},
          items_field: items_field
        )

        expect(result[:excluded_fields]).to eq "name,email"
      end

      it "handles empty excluded_fields" do
        result = described_class.call(
          {excluded_fields: "members,total_items"},
          items_field: items_field
        )

        expect(result).not_to have_key(:excluded_fields)
      end
    end

    context "when both fields and excluded_fields are provided" do
      it "handles both correctly" do
        result = described_class.call(
          {
            fields: "name,email",
            excluded_fields: "members,total_items,other"
          },
          items_field: items_field
        )

        expect(result[:fields]).to eq "name,email,members,total_items"
        expect(result[:excluded_fields]).to eq "other"
      end
    end
  end
end
