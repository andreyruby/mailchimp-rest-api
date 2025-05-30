# frozen_string_literal: true

RSpec.describe MailchimpAPI::Campaign::Content do
  it_behaves_like "endpoint",
    api_method: :update,
    http_method: :put,
    path: "/campaigns/%<campaign_id>s/content",
    path_args: {campaign_id: "123"}

  it_behaves_like "endpoint",
    api_method: :show,
    http_method: :get,
    path: "/campaigns/%<campaign_id>s/content",
    path_args: {campaign_id: "123"}
end
