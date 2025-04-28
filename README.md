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

We have two specific methods:

- `MailchimpAPI#each_page(response)` - iterates over current and each next page
  response
- `MailchimpAPI#each_page_item(response, items: :members)` - iterates over
  each item (each member in this case)

Example:

```ruby
first_page = MailchimpAPI.audience_members.list(list_id, query: { count: 100 }

MailchimpAPI.each_page(first_page) do |response|
  puts response.body
end

MailchimpAPI.each_page_item(first_page, items: :members) do |item|
  puts item[:email_address]
end
```

## Request

...

## Errors

...

## APIs

...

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
