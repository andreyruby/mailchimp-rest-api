# frozen_string_literal: true

RSpec.describe MailchimpAPI::Audiences do
  it_behaves_like "endpoint",
    api_method: :list,
    http_method: :get,
    path: "/lists",
    path_args: {}

  it_behaves_like "endpoint",
    api_method: :create,
    http_method: :post,
    path: "/lists",
    path_args: {}

  it_behaves_like "endpoint",
    api_method: :update,
    http_method: :patch,
    path: "/lists/%<list_id>s",
    path_args: {list_id: "789"}

  it_behaves_like "endpoint",
    api_method: :show,
    http_method: :get,
    path: "/lists/%<list_id>s",
    path_args: {list_id: "789"}

  it_behaves_like "endpoint",
    api_method: :delete,
    http_method: :delete,
    path: "/lists/%<list_id>s",
    path_args: {list_id: "789"}

  it_behaves_like "each_endpoint",
    collection_name: :lists,
    path_args: {}

  it_behaves_like "endpoint",
    api_method: :batch_update_members,
    http_method: :post,
    path: "/lists/%<list_id>s",
    path_args: {list_id: "789"}
end
