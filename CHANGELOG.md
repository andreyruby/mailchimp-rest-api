# CHANGELOG

## [Unreleased]

## [0.7.0] - 2026-12-16

- Validate the data center part of `api_key` (`<token>-<dc>`, e.g. `-us21`)
  strictly: it is used in the API host name, and a crafted key could send
  requests and the key to another host
- Hide the API key from `Client#inspect` and `Request#inspect` (also used by
  `pp`), so it does not end up in consoles, logs or error reports
- Response bodies use the response charset (UTF-8) instead of binary strings;
  set `http_opts: {response_body_encoding: false}` for the old behavior
- Add `Response#json_parse_error` to tell a broken JSON body from a non-JSON one
- Add `retries: {max_retry_after:}` to honour `Retry-After` on retried 429/5xx
  responses up to that many seconds, and stop retrying when it asks to wait
  longer (off by default)
- Validate IDs in resource paths (hexadecimal, or numeric for segment and
  merge field IDs) and raise `ArgumentError` otherwise, so an ID such as
  `../campaigns/1` or `1?a=b` can't change the requested endpoint
- Raise `ArgumentError` for request paths that lead to another host than the
  Mailchimp API, so the API key is never sent elsewhere

## [0.6.0] - 2026-12-16

- Drop support for end-of-life Rubies: Ruby 3.3 or newer is now required
- Fix reading gzip-compressed error responses. Requests had no
  `Accept-Encoding`, Mailchimp answered errors with gzip, and `error_title`,
  `error_detail` and other error fields were lost. Requests now send Net::HTTP's
  default `Accept-Encoding` and Net::HTTP decompresses the response.

## [0.5.1] - 2025-06-04

- Fix audience merge-fields API path (#15)

## [0.5.0] - 2025-06-01

- add audiences APIs
- add audience merge-fields APIs
- add campaigns APIs
- add campaign-folders APIs
- add campaign-content APIs

## [0.4.1] - 2025-04-29

- Fix all fields were returned in `#each` request, even if not requested
- Tests against jruby-10.0 and truffleruby-24.2.1

## [0.4.0] - 2025-04-29

- Add YARD documentation
- Add audience/segments APIs
   - List segments
   - Create segment
   - Show segment
   - Update segment
   - Delete segment
   - Batch add/remove members to segment
- Add audience/segment_members APIs
   - List members in segment
   - Add member to segment
   - Remove member from segment

## [0.3.0] - 2025-04-29

- Remove `Client#each_page`, `Client#each_page_item`, `Client#next_page` methods
- Add `<Resource>#each` method instead of `Client#each_page`,
  `Client#each_page_item`, `Client#next_page` methods. It iterates over each
  item on each page.

```ruby
# before
MailchimpAPI.each_page_item(MailchimpAPI.audience_members.list(list_id), items: 'members') { |member| ... }

# after
MailchimpAPI.audience_members.each(list_id) { |member| ... }
```

## [0.2.0] - 2025-04-28

- Add audience/interest_categories APIs
- Add audience/interests APIs
- Add audience/webhooks APIs

## [0.1.0] - 2025-04-28

Change `#each_page_item` method arguments from
`each_page_item(init_page, items_name)` to
`each_page_item(init_page, items: items_name)`

## [0.0.1] - 2025-04-25

- Initial release
