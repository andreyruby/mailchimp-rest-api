# Mailchimp REST API (Marketing)

## Installation

```bash
bundle add mailchimp-rest-api
```

## Features

- Supported Ruby Versions - *(2.6 .. 3.3), head, jruby-9.4, truffleruby-24*
- No dependencies;
- Auto-retries (configured);
- Pagination methods

## Usage

```ruby
# Setup client
MailchimpAPI.client = MailchimpAPI::Client.new(api_key: ENV['MAILCHIMP_API_KEY'])

# Call any HTTP API
MailchimpAPI.post(path, query: query, body: body, headers: headers)
MailchimpAPI.get(path, query: query, body: body, headers: headers)
MailchimpAPI.patch(path, query: query, body: body, headers: headers)
MailchimpAPI.put(path, query: query, body: body, headers: headers)
MailchimpAPI.delete(path, query: query, body: body, headers: headers)

# Call any defined REST API (defined in lib/resources)
MailchimpAPI::Audience::Members.show(audience_id, email, query: query)
MailchimpAPI::Audience::Members.create(audience_id, body: body)

# Or call it via shortcuts (defined in lib/client/api_methods.rb)
MailchimpAPI.audience_members.show(audience_id, email, query: query)
MailchimpAPI.audience_members.create(audience_id, body: body)
```

### Response

`Response` object is returned after each `API` request.

#### Original HTTP response data

- `response.http_status` - response HTTP status as Integer
- `response.http_body` - response body as String
- `response.http_headers` - response headers as Hash with String keys
- `response.http_response` - original Net::HTTP::Response object
- `response.request` - Request object that was used to get this response

#### Parsed JSON body methods

- `response.body` - parsed JSON body, keys are Symbols
- `response[:field]` - gets `:field` attribute from parsed body,
  returns nil if response have no such key
- `response.fetch(:field)` - gets `:field` attribute from parsed body,
  raises KeyError if response has no such key

#### Error check methods

- `response.success?` - checks HTTP status code is 2xx
- `response.failed?` - checks HTTP status code is not 2xx

## Errors

All error classes inherit from `MailchimpAPI::Error` and provide:

- `error_type` - Error type returned by Mailchimp
- `error_title` - Error title or response error class name
- `error_status` - Error status or HTTP status
- `error_detail` - Error description from Mailchimp
- `error_fields` - Field-specific errors
- `error_instance` - Error ID from Mailchimp
- `response` - Response object
- `request` - Request object

MailchimpAPI provides specific error classes for different types of errors:

### Network Errors

- `MailchimpAPI::Errors::NetworkError` - Raised when a network error occurs
  during request execution

### HTTP Status Code Errors

- `MailchimpAPI::Errors::BadRequest` (400) - Invalid request parameters
- `MailchimpAPI::Errors::Unauthorized` (401) - Invalid API key
- `MailchimpAPI::Errors::Forbidden` (403) - Insufficient permissions
- `MailchimpAPI::Errors::NotFound` (404) - Resource not found
- `MailchimpAPI::Errors::MethodNotAllowed` (405) - HTTP method not allowed
- `MailchimpAPI::Errors::RequestURITooLong` (414) - Request URI too long
- `MailchimpAPI::Errors::UnprocessableEntity` (422) - Request validation failed
- `MailchimpAPI::Errors::UpgradeRequired` (426) - API version upgrade required
- `MailchimpAPI::Errors::TooManyRequests` (429) - Rate limit exceeded
- `MailchimpAPI::Errors::ServerError` (5xx) - Mailchimp server error

Example:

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

## Configuration options

MailchimpAPI client accepts this additional options:

- `:retries`
- `:http_opts`

### Option `:retries`

This is a Hash with retries configuration.
By default retries are enabled, 4 retries with 0, 0.25, 0.75, 1.5 seconds delay.
Default config: `{enabled: true, count: 4, sleep: [0, 0.25, 0.75, 1.5]}`.
New options are merged with defaults.
Please keep `sleep` array same size as `count`.

Retries happen on any network error, on 409, 429, 5xx response status code.

```ruby
client = MailchimpAPI::Client.new(
  retries: {enabled: !Rails.env.test?, count: 5, sleep: [0, 0.25, 0.75, 1.5, 2]}
  # ...
)
```

### Option `:http_opts`

This are the options that are provided to the `Net::HTTP.start` method,
like `:read_timeout`, `:write_timeout`, etc.

You can find full list of available options here <https://docs.ruby-lang.org/en/master/Net/HTTP.html#method-c-start>
(Please choose you version of ruby).

By default it is an empty hash.

```ruby
client = MailchimpAPI::Client.new(
  http_opts: {read_timeout: 30, write_timeout: 30, open_timeout: 30}
  # ...
)
```

## Pagination

All REST resources have `#each` method. Example:

```ruby
MailchimpAPI.audience_members.each(list_id) { |member| ... }
MailchimpAPI.audience_member_tags.each(list_id, member_id) { |tag| ... }
```

`Each` method accepts `query`, `body` and `headers` as any other API.
By default it requests 1000 items on each page, but it is configurable through
`query` parameter. Example:

```ruby
MailchimpAPI.audience_members.each(list_id, query: { count: 100 }) { |member| ... }
```

## Request

...

## APIs

### Audience Members

- List `MailchimpAPI.audience_members.get(audience_id)`
- Create `MailchimpAPI.audience_members.create(audience_id, body: body)`
- Show `MailchimpAPI.audience_members.show(audience_id, email)`
- Update `MailchimpAPI.audience_members.update(audience_id, email, body: body)`
- Add or Update `MailchimpAPI.audience_members.add_or_update(audience_id, email, body: body)`
- Archive `MailchimpAPI.audience_members.delete(audience_id, email)`
- Delete Permanently `MailchimpAPI.audience_members.delete(audience_id, email)`

### Audience Member Tags

- List `MailchimpAPI.audience_member_tags.get(audience_id, email)`
- Create `MailchimpAPI.audience_member_tags.create(audience_id, email, body: body)`

### Audience Segments

- List `MailchimpAPI.audience_segments.list(list_id)`
- Create `MailchimpAPI.audience_segments.create(list_id, body: body)`
- Show `MailchimpAPI.audience_segments.show(list_id, segment_id)`
- Update `MailchimpAPI.audience_segments.update(list_id, segment_id, body: body)`
- Delete `MailchimpAPI.audience_segments.delete(list_id, segment_id)`
- Batch Add/Remove Members `MailchimpAPI.audience_segments.batch_add_or_remove_members(list_id, segment_id, body: body)`

### Audience Segment Members

- List `MailchimpAPI.audience_segment_members.list(list_id, segment_id)`
- Create `MailchimpAPI.audience_segment_members.create(list_id, segment_id, body: body)`
- Delete `MailchimpAPI.audience_segment_members.delete(list_id, segment_id, email)`

### Audience Interest Categories

- List `MailchimpAPI.audience_interest_categories.get(audience_id)`
- Create `MailchimpAPI.audience_interest_categories.create(audience_id, body: body)`
- Show `MailchimpAPI.audience_interest_categories.show(audience_id, webhook_id)`
- Update `MailchimpAPI.audience_interest_categories.update(audience_id, webhook_id, body: body)`
- Delete `MailchimpAPI.audience_interest_categories.delete(audience_id, webhook_id)`

### Audience Interests

- List `MailchimpAPI.audience_interests.get(audience_id)`
- Create `MailchimpAPI.audience_interests.create(audience_id, body: body)`
- Show `MailchimpAPI.audience_interests.show(audience_id, webhook_id)`
- Update `MailchimpAPI.audience_interests.update(audience_id, webhook_id, body: body)`
- Delete `MailchimpAPI.audience_interests.delete(audience_id, webhook_id)`

### Audience Webhooks

- List `MailchimpAPI.audience_webhooks.get(audience_id)`
- Create `MailchimpAPI.audience_webhooks.create(audience_id, body: body)`
- Show `MailchimpAPI.audience_webhooks.show(audience_id, webhook_id)`
- Update `MailchimpAPI.audience_webhooks.update(audience_id, webhook_id, body: body)`
- Delete `MailchimpAPI.audience_webhooks.delete(audience_id, webhook_id)`

## Development

```bash
  rubocop
  rspec
  mdl README.md CHANGELOG.md RELEASE.md
```

## Contributing

Bug reports and pull requests are welcome on GitHub at <https://github.com/aglushkov/mailchimp-rest-api>.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

[pagination]: #pagination
