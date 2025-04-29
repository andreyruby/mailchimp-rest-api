# frozen_string_literal: true

RSpec.describe MailchimpAPI::Audience::SegmentMembers do
  it_behaves_like "endpoint",
    api_method: :list,
    http_method: :get,
    path: "/lists/%<list_id>s/segments/%<segment_id>s/members",
    path_args: {list_id: "123", segment_id: "456"}

  it_behaves_like "endpoint",
    api_method: :create,
    http_method: :post,
    path: "/lists/%<list_id>s/segments/%<segment_id>s/members",
    path_args: {list_id: "123", segment_id: "456"}

  it_behaves_like "endpoint",
    api_method: :delete,
    http_method: :delete,
    path: "/lists/%<list_id>s/segments/%<segment_id>s/members/%<subscriber_hash>s",
    path_args: {list_id: "123", segment_id: "456", email: "jane@example.com"}

  it_behaves_like "each_endpoint",
    collection_name: :members,
    path_args: {list_id: "123", segment_id: "456"}
end
