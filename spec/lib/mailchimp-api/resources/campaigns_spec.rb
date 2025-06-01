# frozen_string_literal: true

RSpec.describe MailchimpAPI::Campaigns do
  it_behaves_like "endpoint",
    api_method: :list,
    http_method: :get,
    path: "/campaigns",
    path_args: {}

  it_behaves_like "endpoint",
    api_method: :create,
    http_method: :post,
    path: "/campaigns",
    path_args: {}

  it_behaves_like "endpoint",
    api_method: :update,
    http_method: :patch,
    path: "/campaigns/%<campaign_id>s",
    path_args: {campaign_id: "789"}

  it_behaves_like "endpoint",
    api_method: :show,
    http_method: :get,
    path: "/campaigns/%<campaign_id>s",
    path_args: {campaign_id: "789"}

  it_behaves_like "endpoint",
    api_method: :delete,
    http_method: :delete,
    path: "/campaigns/%<campaign_id>s",
    path_args: {campaign_id: "789"}

  it_behaves_like "each_endpoint",
    collection_name: :campaigns,
    path_args: {}

  it_behaves_like "endpoint",
    api_method: :cancel_send,
    http_method: :post,
    path: "/campaigns/%<campaign_id>s/actions/cancel-send",
    path_args: {campaign_id: "789"}

  it_behaves_like "endpoint",
    api_method: :action_send,
    http_method: :post,
    path: "/campaigns/%<campaign_id>s/actions/send",
    path_args: {campaign_id: "789"}

  it_behaves_like "endpoint",
    api_method: :schedule,
    http_method: :post,
    path: "/campaigns/%<campaign_id>s/actions/schedule",
    path_args: {campaign_id: "789"}

  it_behaves_like "endpoint",
    api_method: :unschedule,
    http_method: :post,
    path: "/campaigns/%<campaign_id>s/actions/unschedule",
    path_args: {campaign_id: "789"}

  it_behaves_like "endpoint",
    api_method: :pause,
    http_method: :post,
    path: "/campaigns/%<campaign_id>s/actions/pause",
    path_args: {campaign_id: "789"}

  it_behaves_like "endpoint",
    api_method: :resume,
    http_method: :post,
    path: "/campaigns/%<campaign_id>s/actions/resume",
    path_args: {campaign_id: "789"}

  it_behaves_like "endpoint",
    api_method: :replicate,
    http_method: :post,
    path: "/campaigns/%<campaign_id>s/actions/replicate",
    path_args: {campaign_id: "789"}

  it_behaves_like "endpoint",
    api_method: :test,
    http_method: :post,
    path: "/campaigns/%<campaign_id>s/actions/test",
    path_args: {campaign_id: "789"}

  it_behaves_like "endpoint",
    api_method: :resend,
    http_method: :post,
    path: "/campaigns/%<campaign_id>s/actions/create-resend",
    path_args: {campaign_id: "789"}
end
