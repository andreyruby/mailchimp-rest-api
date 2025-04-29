# frozen_string_literal: true

RSpec.describe MailchimpAPI::Audience::MemberTags do
  it_behaves_like "endpoint",
    api_method: :list,
    http_method: :get,
    path: "/lists/%<list_id>s/members/%<subscriber_hash>s/tags",
    path_args: {list_id: "123", email: "jane@example.com"}

  it_behaves_like "endpoint",
    api_method: :create,
    http_method: :post,
    path: "/lists/%<list_id>s/members/%<subscriber_hash>s/tags",
    path_args: {list_id: "123", email: "jane@example.com"}

  it_behaves_like "each_endpoint",
    collection_name: :tags,
    path_args: {list_id: "123", email: "jane@example.com"}
end
