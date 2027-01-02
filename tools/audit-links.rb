# frozen_string_literal: true

require "cgi"
require "ipaddr"
require "net/http"
require "nokogiri"
require "openssl"
require "uri"
require "yaml"

module LinkAudit
  SITE = "https://thezentester.com"
  # Historical challenge endpoints are examples, including state-changing APIs.
  LABS = %w[
    holidayhackchallenge.com kringlecon.com northpole-ssh-certs-fa.azurewebsites.net
    elfhunt.org frost-y-book.com frostbit.app haugfactory.com
    boredsporcrowboatsociety.com glamtarielsfountain.com
  ].freeze
  NON_PUBLIC = %w[
    0.0.0.0/8 100.64.0.0/10 192.0.0.0/24 192.0.2.0/24 198.18.0.0/15
    198.51.100.0/24 203.0.113.0/24 224.0.0.0/3 2001:db8::/32 2002::/16
  ].map { |range| IPAddr.new(range) }.freeze

  module_function

  def exceptions(path = File.join(__dir__, "link-exceptions.yml"))
    entries = YAML.safe_load_file(path, fallback: {})
    raise ArgumentError, "Expected a mapping of URLs to reasons in #{path}" unless entries.is_a?(Hash)

    entries.each do |url, reason|
      uri = URI.parse(url.to_s)
      unless uri.is_a?(URI::HTTP) && uri.host && !uri.fragment && !uri.userinfo &&
             reason.is_a?(String) && !reason.strip.empty?
        raise ArgumentError, "Use an exact HTTP(S) destination without a fragment and a reason in #{path}"
      end
    end
    entries
  end

  def links(root)
    sources = Hash.new { |hash, url| hash[url] = [] }
    pages = Dir.glob("{posts/*,about}/index.html", base: root)
    abort "No posts found. Build the production site first." unless pages.any? { |p| p.start_with?("posts/") }

    pages.each do |page|
      doc = Nokogiri::HTML5(File.read(File.join(root, page)))
      content = doc.at_css("main .content") or abort "Missing article body in #{page}"
      content.css("a[href], img[src], video[src], source[src]").each do |node|
        next if node.ancestors("pre, code").any?

        url = (node["href"] || node["src"]).strip.split("#", 2).first
        next unless url&.match?(%r{\A(https?:)?//}i)

        url = "https:#{url}" if url.start_with?("//")
        next if url.match?(%r{\Ahttps?://(?:www\.)?thezentester\.(?:com|github\.io)(?:/|\?|$)}i)

        sources[url] << page.delete_suffix("index.html")
      end
    end
    sources
  end

  def skip?(uri)
    host = uri.host.to_s.downcase.delete_suffix(".")
    !uri.is_a?(URI::HTTP) || uri.userinfo || uri.port != uri.default_port ||
      !host.match?(/\.[a-z]{2,}\z/) || host.end_with?(".local", ".localhost", ".internal") ||
      LABS.any? { |domain| host == domain || host.end_with?(".#{domain}") }
  end

  def public_address?(address)
    ip = IPAddr.new(address).native
    return false if ip.private? || ip.loopback? || ip.link_local?
    return false if ip.ipv6? && !IPAddr.new("2000::/3").include?(ip)

    NON_PUBLIC.none? { |range| range.include?(ip) }
  end

  def request(uri)
    # Pin the checked address on each hop while retaining the hostname for TLS.
    addresses = Addrinfo.getaddrinfo(uri.host, uri.port, nil, :STREAM, timeout: 5)
    address = addresses.find(&:ipv4?) || addresses.first
    return unless public_address?(address.ip_address)

    http = Net::HTTP.new(uri.host, uri.port, nil)
    http.ipaddr = address.ip_address
    http.use_ssl = uri.scheme == "https"
    http.open_timeout = http.read_timeout = 8
    http.max_retries = 0
    # GET avoids false positives from sites that reject HEAD. Stop before the body.
    http.request_get(uri.request_uri, "User-Agent" => "TheZenTester-LinkAudit/1.0 (+#{SITE})") do |response|
      return response
    end
  end

  def check(url, fetch = method(:request), except: {})
    return :excepted if except.key?(url)

    uri = URI.parse(url)
    6.times do
      return :skipped if skip?(uri) || except.key?(uri.to_s.split("#", 2).first)

      response = fetch.call(uri)
      return :skipped unless response
      return :ok if response.is_a?(Net::HTTPSuccess)
      return response.code unless response.is_a?(Net::HTTPRedirection) && response["location"]

      uri = uri.merge(response["location"])
    end
    "Redirect limit"
  rescue URI::Error, ArgumentError
    "Invalid URL"
  rescue SocketError, SystemCallError, IOError, Timeout::Error, OpenSSL::SSL::SSLError, Net::HTTPBadResponse => e
    e.class.name
  end

  def audit(urls, except: {})
    queue = Queue.new
    urls.group_by { |url| url.split("/", 4)[2] }.each_value { |group| queue << group }
    queue.close
    Array.new(4) do
      Thread.new do
        results = {}
        while (group = queue.pop)
          group.each { |url| results[url] = check(url, except: except) }
        end
        results
      end
    end.flat_map { |thread| thread.value.to_a }.to_h
  end

  def report(sources, results, except: {}, output: $stdout)
    findings = results.reject { |_, status| %i[ok skipped excepted].include?(status) }
    missing, review = findings.sort.partition { |_, status| %w[404 410].include?(status) }
    ignored = results.select { |_, status| status == :excepted }.keys.sort
    output.puts "## External link audit", ""
    output.puts "#{sources.size} destinations · #{results.values.count(:ok)} reachable · " \
         "#{missing.size} likely missing · #{review.size} need review · #{results.values.count(:skipped)} skipped · " \
         "#{ignored.size} #{ignored.one? ? 'exception' : 'exceptions'}"
    output.puts "", "Skipped links include lab examples and non-public destinations. Confirm findings in a browser before editing."
    { "Likely missing" => missing, "Needs review" => review }.each do |title, rows|
      next if rows.empty?

      output.puts "", "### #{title}", "", "| Result | Destination | Linked from |", "| --- | --- | --- |"
      rows.each do |url, status|
        posts = sources.fetch(url).uniq.map { |path| "[#{path.split('/').last}](#{SITE}/#{path})" }
        label = url.gsub(/[|`\r\n]/) { |char| "%%%02X" % char.ord }
        output.puts "| #{status} | `#{label}` | #{posts.join(', ')} |"
      end
    end
    unless ignored.empty?
      output.puts "", "<details><summary>Known exceptions (#{ignored.size})</summary>", ""
      ignored.each do |url|
        output.puts "- `#{url.gsub('`', '%60')}` — #{CGI.escapeHTML(except.fetch(url))}"
      end
      output.puts "", "</details>"
    end
  end
end

if $PROGRAM_NAME == __FILE__
  sources = LinkAudit.links(ARGV.fetch(0, "_site"))
  exceptions = LinkAudit.exceptions
  LinkAudit.report(sources, LinkAudit.audit(sources.keys, except: exceptions), except: exceptions)
end
