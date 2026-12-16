# frozen_string_literal: true

# :nocov:
# Live check that the IDs Mailchimp returns match the formats validated by
# MailchimpAPI::Utils::IDValidation. Excluded unless MAILCHIMP_LIVE_TEST_API_KEY
# is set (see spec_helper):
#
#   MAILCHIMP_LIVE_TEST_API_KEY=<key>-<dc> bundle exec rspec spec/live
#
# Only GET requests are made, and only `id` fields are requested
# (`fields=<items>.id`), so no member data is read and nothing is changed.
# Kinds the account has none of are skipped.
RSpec.describe MailchimpAPI::Utils::IDValidation, :live do
  let(:client) do
    MailchimpAPI::Client.new(api_key: ENV.fetch("MAILCHIMP_LIVE_TEST_API_KEY"), retries: {enabled: false})
  end

  let(:list_ids) { fetch_ids("/lists", :lists) }
  let(:checked_list_ids) { list_ids.first(10) } # nested resources of at most 10 audiences

  around do |example|
    WebMock.allow_net_connect!
    example.run
  ensure
    WebMock.disable_net_connect!
  end

  # Paths are built with raw IDs here on purpose: the IDs come from Mailchimp,
  # and this spec checks them, so it must not depend on the validation.
  def fetch_ids(path, items_field, id_field = :id)
    query = {fields: "#{items_field}.#{id_field}", count: 1000}
    client.get(path, query: query).body.fetch(items_field).map { |item| item.fetch(id_field) }
  end

  def expect_valid_ids(ids, format)
    skip "the account has none" if ids.empty?

    invalid_ids = ids.reject do |id|
      described_class.public_send(format, id)
    rescue ArgumentError
      false
    end

    expect(invalid_ids).to be_empty, "#{invalid_ids.size} of #{ids.size} IDs are not #{format}: #{invalid_ids.first(5)}"
  end

  it "returns hexadecimal audience (list) IDs" do
    expect_valid_ids(list_ids, :hex)
  end

  it "returns hexadecimal campaign IDs" do
    expect_valid_ids(fetch_ids("/campaigns", :campaigns), :hex)
  end

  it "returns hexadecimal campaign folder IDs" do
    expect_valid_ids(fetch_ids("/campaign-folders", :folders), :hex)
  end

  it "returns numeric segment IDs" do
    ids = checked_list_ids.flat_map { |list_id| fetch_ids("/lists/#{list_id}/segments", :segments) }
    expect_valid_ids(ids, :numeric)
  end

  it "returns numeric merge field IDs" do
    ids = checked_list_ids.flat_map { |list_id| fetch_ids("/lists/#{list_id}/merge-fields", :merge_fields, :merge_id) }
    expect_valid_ids(ids, :numeric)
  end

  it "returns hexadecimal webhook IDs" do
    ids = checked_list_ids.flat_map { |list_id| fetch_ids("/lists/#{list_id}/webhooks", :webhooks) }
    expect_valid_ids(ids, :hex)
  end

  describe "interests" do
    let(:category_paths) do
      checked_list_ids.flat_map do |list_id|
        fetch_ids("/lists/#{list_id}/interest-categories", :categories)
          .map { |category_id| "/lists/#{list_id}/interest-categories/#{category_id}" }
      end
    end

    it "returns hexadecimal interest category IDs" do
      expect_valid_ids(category_paths.map { |path| path.split("/").last }, :hex)
    end

    it "returns hexadecimal interest IDs" do
      ids = category_paths.flat_map { |path| fetch_ids("#{path}/interests", :interests) }
      expect_valid_ids(ids, :hex)
    end
  end
end
# :nocov:
