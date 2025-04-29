# frozen_string_literal: true

RSpec.describe MailchimpAPI::Audience::Segments do
  it_behaves_like "endpoint",
    api_method: :list,
    http_method: :get,
    path: "/lists/%<list_id>s/segments",
    path_args: {list_id: "123"}

  it_behaves_like "endpoint",
    api_method: :create,
    http_method: :post,
    path: "/lists/%<list_id>s/segments",
    path_args: {list_id: "123"}

  it_behaves_like "endpoint",
    api_method: :show,
    http_method: :get,
    path: "/lists/%<list_id>s/segments/%<segment_id>s",
    path_args: {list_id: "123", segment_id: "456"}

  it_behaves_like "endpoint",
    api_method: :update,
    http_method: :patch,
    path: "/lists/%<list_id>s/segments/%<segment_id>s",
    path_args: {list_id: "123", segment_id: "456"}

  it_behaves_like "endpoint",
    api_method: :delete,
    http_method: :delete,
    path: "/lists/%<list_id>s/segments/%<segment_id>s",
    path_args: {list_id: "123", segment_id: "456"}

  it_behaves_like "endpoint",
    api_method: :batch_add_or_remove_members,
    http_method: :post,
    path: "/lists/%<list_id>s/segments/%<segment_id>s",
    path_args: {list_id: "123", segment_id: "456"}

  it_behaves_like "each_endpoint",
    collection_name: :segments,
    path_args: {list_id: "123"}
end
