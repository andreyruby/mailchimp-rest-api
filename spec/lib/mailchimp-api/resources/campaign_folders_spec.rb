# frozen_string_literal: true

RSpec.describe MailchimpAPI::CampaignFolders do
  it_behaves_like "endpoint",
    api_method: :list,
    http_method: :get,
    path: "/campaign-folders",
    path_args: {}

  it_behaves_like "endpoint",
    api_method: :create,
    http_method: :post,
    path: "/campaign-folders",
    path_args: {}

  it_behaves_like "endpoint",
    api_method: :update,
    http_method: :patch,
    path: "/campaign-folders/%<folder_id>s",
    path_args: {folder_id: "789"}

  it_behaves_like "endpoint",
    api_method: :show,
    http_method: :get,
    path: "/campaign-folders/%<folder_id>s",
    path_args: {folder_id: "789"}

  it_behaves_like "endpoint",
    api_method: :delete,
    http_method: :delete,
    path: "/campaign-folders/%<folder_id>s",
    path_args: {folder_id: "789"}

  it_behaves_like "each_endpoint",
    collection_name: :folders,
    path_args: {}
end
