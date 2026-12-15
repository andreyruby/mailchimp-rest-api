# frozen_string_literal: true

require "socket"

# Minimal one-shot HTTP server on 127.0.0.1 that answers with a raw, prebuilt
# response. Used to exercise real Net::HTTP behaviour (e.g. transparent gzip
# decoding) that WebMock stubs bypass.
class RawHTTPServer
  # @return [Hash{String => String}] headers of the received request, keys downcased
  attr_reader :request_headers

  def initialize(status:, headers:, body:)
    @response = build_response(status, headers, body)
    @request_headers = {}
    @server = TCPServer.new("127.0.0.1", 0)
  end

  def port
    @server.addr[1]
  end

  def url
    "http://127.0.0.1:#{port}"
  end

  # Serves a single request in a background thread, yields, then shuts down
  def serve
    thread = Thread.new { handle(@server.accept) }
    yield self
  ensure
    thread&.join(5)
    @server.close
  end

  private

  def handle(socket)
    read_request(socket)
    socket.write(@response)
  ensure
    socket.close
  end

  def read_request(socket)
    socket.gets # request line
    while (line = socket.gets) && line != "\r\n"
      name, value = line.split(":", 2)
      @request_headers[name.downcase] = value.strip
    end

    length = @request_headers["content-length"].to_i
    socket.read(length) if length.positive?
  end

  def build_response(status, headers, body)
    body = body.b
    head = ["HTTP/1.1 #{status}"]
    headers.merge("content-length" => body.bytesize.to_s, "connection" => "close")
      .each { |name, value| head << "#{name}: #{value}" }

    "#{head.join("\r\n")}\r\n\r\n".b + body
  end
end
