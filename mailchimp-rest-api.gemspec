# frozen_string_literal: true

require_relative "lib/mailchimp-api/version"

Gem::Specification.new do |spec|
  spec.name = "mailchimp-rest-api"
  spec.version = MailchimpAPI::VERSION
  spec.authors = ["Andrey Glushkov"]
  spec.email = ["aglushkov@shakuro.com"]

  spec.summary = "Mailchimp REST API (Marketing)"
  spec.description = "Marketing Mailchimp REST API with no dependencies."
  spec.homepage = "https://github.com/aglushkov/mailchimp-rest-api"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 2.6.0"

  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["documentation_uri"] = "https://www.rubydoc.info/gems/mailchimp-rest-api"
  spec.metadata["changelog_uri"] = spec.homepage + "/blob/master/CHANGELOG.md"

  spec.files = Dir["lib/**/*.rb"] << "VERSION" << "README.md"
  spec.require_paths = ["lib"]
end
