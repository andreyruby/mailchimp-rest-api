# Mailchimp REST API (Marketing)

A Ruby gem for interacting with the Mailchimp Marketing API. This gem provides a clean, intuitive interface for working
with Mailchimp's REST API, featuring automatic retries, pagination support, and comprehensive error handling.

## Features

- Supports Ruby versions: 2.6 through 3.3, head, jruby-9.4, truffleruby-24
- Zero dependencies
- Configurable auto-retries
- Built-in pagination support
- Comprehensive error handling
- Clean, intuitive API interface

## Installation

Add this line to your application's Gemfile:

```console
gem 'mailchimp-rest-api'
```

And then execute:

```console
bundle install
```

## Quick Start

```ruby
# Configure the client
MailchimpAPI.client = MailchimpAPI::Client.new(
  api_key: ENV['MAILCHIMP_API_KEY']
)

# Example: Add a member to an audience
response = MailchimpAPI.audience_members.create(
  'audience_id',
  body: {
    email_address: 'user@example.com',
    status: 'subscribed',
    merge_fields: {
      FNAME: 'John',
      LNAME: 'Doe'
    }
  }
)

if response.success?
  puts "Member added successfully!"
else
  puts "Failed to add member: #{response.body['detail']}"
end
```

## Configuration

### Client Configuration

The client accepts several configuration options:

```ruby
client = MailchimpAPI::Client.new(
  api_key: ENV['MAILCHIMP_API_KEY'],
  retries: {
    enabled: true,
    count: 4,
    sleep: [0, 0.25, 0.75, 1.5]  # Retry delays in seconds
  },
  http_opts: {
    read_timeout: 30,
    write_timeout: 30,
    open_timeout: 30
  }
)
```

### Retry Configuration

By default, the client will retry failed requests with the following configuration:

- Enabled: true
- Retry count: 4
- Delay between retries: 0, 0.25, 0.75, 1.5 seconds

Retries are triggered for:

- Network errors
- HTTP status codes: 409, 429, and 5xx responses

### HTTP Options

You can configure various HTTP options that are passed to `Net::HTTP.start`. Common options include:

- `read_timeout`
- `write_timeout`
- `open_timeout`

## API Usage

### Making Requests

You can make HTTP requests directly:

```ruby
# GET request
response = MailchimpAPI.get('/lists/audience_id/members')

# POST request
response = MailchimpAPI.post(
  '/lists/audience_id/members',
  body: { email_address: 'user@example.com' }
)
```

### Working with Responses

The response object provides several useful methods:

```ruby
response = MailchimpAPI.get('/some/path')

# Check response status
response.success?  # true for 2xx status codes
response.failed?   # true for non-2xx status codes

# Access response data
response.body      # Parsed JSON body (symbolized keys)
response[:field]   # Access specific field (returns nil if missing)
response.fetch(:field)  # Access field (raises KeyError if missing)

# Access HTTP details
response.http_status
response.http_body
response.http_headers
```

### Error Handling

The gem provides specific error classes for different types of errors:

```ruby
begin
  MailchimpAPI.audience_members.create(audience_id, body: body)
rescue MailchimpAPI::Errors::UnprocessableEntity => e
  puts "Validation failed: #{e.error_detail}"
  puts "Field errors: #{e.error_fields}"
rescue MailchimpAPI::Errors::NetworkError => e
  puts "Network error: #{e.error_detail}"
end
```

Available error classes:

- `NetworkError` - Network-related issues
- `BadRequest` (400) - Invalid request parameters
- `Unauthorized` (401) - Invalid API key
- `Forbidden` (403) - Insufficient permissions
- `NotFound` (404) - Resource not found
- `UnprocessableEntity` (422) - Request validation failed
- `TooManyRequests` (429) - Rate limit exceeded
- `ServerError` (5xx) - Mailchimp server error

## API Resources

### Audience Members

```ruby
# List members
MailchimpAPI.audience_members.get(audience_id)

# Create member
MailchimpAPI.audience_members.create(audience_id, body: {
  email_address: 'user@example.com',
  status: 'subscribed'
})

# Get member
MailchimpAPI.audience_members.show(audience_id, 'user@example.com')

# Update member
MailchimpAPI.audience_members.update(audience_id, 'user@example.com', body: {
  status: 'unsubscribed'
})

# Add or update member
MailchimpAPI.audience_members.add_or_update(audience_id, 'user@example.com', body: {
  status: 'subscribed'
})

# Archive member
MailchimpAPI.audience_members.delete(audience_id, 'user@example.com')
```

### Pagination

All resources support pagination through the `each` method:

```ruby
# Iterate through all members
MailchimpAPI.audience_members.each(audience_id) do |member|
  puts member['email_address']
end

# Configure page size
MailchimpAPI.audience_members.each(audience_id, query: { count: 100 }) do |member|
  puts member['email_address']
end
```

## Development

After checking out the repo, run:

```bash
bundle install
```

To run tests:

```bash
bundle exec rspec
```

To run linters:

```bash
bundle exec rubocop
bundle exec mdl README.md CHANGELOG.md RELEASE.md
```

## Contributing

Bug reports and pull requests are welcome on GitHub at [https://github.com/andreyruby/mailchimp-rest-api](https://github.com/andreyruby/mailchimp-rest-api).

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
