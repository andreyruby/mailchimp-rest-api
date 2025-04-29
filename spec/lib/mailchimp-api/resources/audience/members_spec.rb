# frozen_string_literal: true

RSpec.describe MailchimpAPI::Audience::Members do
  it_behaves_like "endpoint",
    api_method: :list,
    http_method: :get,
    path: "/lists/%<list_id>s/members",
    path_args: {list_id: "123"}

  it_behaves_like "endpoint",
    api_method: :create,
    http_method: :post,
    path: "/lists/%<list_id>s/members",
    path_args: {list_id: "123"}

  it_behaves_like "endpoint",
    api_method: :update,
    http_method: :patch,
    path: "/lists/%<list_id>s/members/%<subscriber_hash>s",
    path_args: {list_id: "123", email: "jane@example.com"}

  it_behaves_like "endpoint",
    api_method: :show,
    http_method: :get,
    path: "/lists/%<list_id>s/members/%<subscriber_hash>s",
    path_args: {list_id: "123", email: "jane@example.com"}

  it_behaves_like "endpoint",
    api_method: :archive,
    http_method: :delete,
    path: "/lists/%<list_id>s/members/%<subscriber_hash>s",
    path_args: {list_id: "123", email: "jane@example.com"}

  it_behaves_like "endpoint",
    api_method: :add_or_update,
    http_method: :put,
    path: "/lists/%<list_id>s/members/%<subscriber_hash>s",
    path_args: {list_id: "123", email: "jane@example.com"}

  it_behaves_like "endpoint",
    api_method: :delete_permanent,
    http_method: :post,
    path: "/lists/%<list_id>s/members/%<subscriber_hash>s/actions/delete-permanent",
    path_args: {list_id: "123", email: "jane@example.com"}

  it_behaves_like "each_endpoint",
    collection_name: :members,
    path_args: {list_id: "123"}
end
