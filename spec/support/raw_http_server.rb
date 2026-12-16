# frozen_string_literal: true

require "socket"

# Minimal one-shot HTTP server on 127.0.0.1 that answers with a raw, prebuilt
# response. Used to exercise real Net::HTTP behaviour (e.g. transparent gzip
# decoding) that WebMock stubs bypass.
class RawHTTPServer
  # @return [Hash{String => String}] headers of the received request, keys downcased
  attr_reader :request_headers

  # @param chunked [Boolean] send body with "transfer-encoding: chunked"
  # @param delay [Numeric, nil] seconds to wait before answering
  def initialize(status:, headers:, body:, chunked: false, delay: nil)
    @response = build_response(status, headers, body, chunked)
    @delay = delay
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

    begin
      yield self
    ensure
      thread.join(5)
      @server.close
    end
  end

  private

  def handle(socket)
    read_request(socket)
    sleep(@delay) if @delay
    socket.write(@response)
  rescue IOError, SystemCallError
    # client gave up (e.g. read timeout) and closed the connection
  ensure
    socket.close
  end

  def read_request(socket)
    socket.gets # request line
    while (line = socket.gets) && line != "\r\n"
      name, value = line.split(":", 2)
      @request_headers[name.downcase] = value.strip
    end

    socket.read(@request_headers["content-length"].to_i)
  end

  def build_response(status, headers, body, chunked)
    body = body.b
    headers = headers.merge("connection" => "close")
    if chunked
      headers["transfer-encoding"] = "chunked"
      body = chunk(body)
    else
      headers["content-length"] = body.bytesize.to_s
    end

    head = ["HTTP/1.1 #{status}"] + headers.map { |name, value| "#{name}: #{value}" }
    "#{head.join("\r\n")}\r\n\r\n".b + body
  end

  # Splits body into chunks of up to 8 bytes, chunked transfer coding format
  def chunk(body)
    chunks = body.bytes.each_slice(8).map { |bytes| bytes.pack("C*") }
    chunks.map { |part| "#{part.bytesize.to_s(16)}\r\n".b + part + "\r\n".b }.join.b + "0\r\n\r\n".b
  end
end
