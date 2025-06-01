# frozen_string_literal: true

RSpec.describe MailchimpAPI::Audience::Interests do
  it_behaves_like "endpoint",
    api_method: :list,
    http_method: :get,
    path: "/lists/%<list_id>s/interest-categories/%<interest_category_id>s/interests",
    path_args: {list_id: "123", interest_category_id: "456"}

  it_behaves_like "endpoint",
    api_method: :create,
    http_method: :post,
    path: "/lists/%<list_id>s/interest-categories/%<interest_category_id>s/interests",
    path_args: {list_id: "123", interest_category_id: "456"}

  it_behaves_like "endpoint",
    api_method: :update,
    http_method: :patch,
    path: "/lists/%<list_id>s/interest-categories/%<interest_category_id>s/interests/%<interest_id>s",
    path_args: {list_id: "123", interest_category_id: "456", interest_id: "789"}

  it_behaves_like "endpoint",
    api_method: :show,
    http_method: :get,
    path: "/lists/%<list_id>s/interest-categories/%<interest_category_id>s/interests/%<interest_id>s",
    path_args: {list_id: "123", interest_category_id: "456", interest_id: "789"}

  it_behaves_like "endpoint",
    api_method: :delete,
    http_method: :delete,
    path: "/lists/%<list_id>s/interest-categories/%<interest_category_id>s/interests/%<interest_id>s",
    path_args: {list_id: "123", interest_category_id: "456", interest_id: "789"}

  it_behaves_like "each_endpoint",
    collection_name: :interests,
    path_args: {list_id: "123", interest_category_id: "456"}
end
