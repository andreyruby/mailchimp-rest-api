# frozen_string_literal: true

require_relative "lib/mailchimp-api/version"

Gem::Specification.new do |spec|
  spec.name = "mailchimp-rest-api"
  spec.version = MailchimpAPI::VERSION
  spec.authors = ["Andrey Glushkov"]
  spec.email = ["andreyruby@yandex.ru"]

  spec.summary = "Mailchimp REST API (Marketing)"
  spec.description = "Marketing Mailchimp REST API with no dependencies."
  spec.homepage = "https://github.com/andreyruby/mailchimp-rest-api"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 2.6.0"

  spec.metadata = {
    "bug_tracker_uri" => spec.homepage + "/issues",
    "changelog_uri" => spec.homepage + "/CHANGELOG.md",
    "documentation_uri" => spec.homepage + "/README.md",
    "homepage_uri" => spec.homepage,
    "source_code_uri" => spec.homepage + "/tree/v#{spec.version}"
  }

  spec.files = Dir["lib/**/*.rb"] << "VERSION" << "README.md"
  spec.require_paths = ["lib"]
end
