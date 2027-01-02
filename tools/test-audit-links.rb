# frozen_string_literal: true

require "tmpdir"
require "stringio"
require_relative "audit-links"

Dir.mktmpdir do |root|
  %w[posts/example about].each do |page|
    FileUtils.mkdir_p("#{root}/#{page}")
    File.write("#{root}/#{page}/index.html", <<~HTML)
      <a href="https://theme.example/">Footer</a>
      <main><div class="content">
        <a href="https://external.example/doc#first">First</a>
        <a href="//external.example/doc#second">Second</a>
        <a href="/archives/">Archives</a>
        <a href="https://thezentester.com/about/">About</a>
        <pre><code><a href="https://lab.example/">Example</a></code></pre>
        <img src="https://external.example/image.gif">
      </div></main>
    HTML
  end
  sources = LinkAudit.links(root)
  raise "Unexpected destinations" unless sources.keys.sort == %w[https://external.example/doc https://external.example/image.gif]
  raise "Missing source pages" unless sources.values.all? { |pages| pages.uniq.sort == %w[about/ posts/example/] }
end

%w[127.0.0.1 10.0.0.1 169.254.169.254 ::1 ::ffff:192.168.1.1 fe80::1].each do |ip|
  raise "Non-public address accepted" if LinkAudit.public_address?(ip)
end
raise "Public address rejected" unless LinkAudit.public_address?("185.199.108.153")

def redirect(location)
  response = Net::HTTPFound.new("1.1", "302", "Found")
  response["location"] = location
  response
end

fetch = lambda do |uri|
  case uri.path
  when "/moved" then redirect("/ok")
  when "/ok" then Net::HTTPOK.new("1.1", "200", "OK")
  when "/missing" then Net::HTTPNotFound.new("1.1", "404", "Not Found")
  when "/blocked" then Net::HTTPForbidden.new("1.1", "403", "Forbidden")
  when "/lab" then redirect("https://northpole-ssh-certs-fa.azurewebsites.net/api/create-cert")
  when "/local" then redirect("http://127.0.0.1/")
  when "/timeout" then raise Net::ReadTimeout
  else raise "Unexpected request"
  end
end
{ "moved" => :ok, "missing" => "404", "blocked" => "403", "lab" => :skipped,
  "local" => :skipped, "timeout" => "Net::ReadTimeout" }.each do |path, expected|
  raise "Wrong result for #{path}" unless LinkAudit.check("https://external.example/#{path}", fetch) == expected
end

Dir.mktmpdir do |root|
  url = "https://storage.googleapis.com/hhc22_player_assets/boriaArtifacts.zip"
  file = File.join(root, "exceptions.yml")
  File.write(file, %("#{url}": "Retired challenge download"\n))
  exceptions = LinkAudit.exceptions(file)
  never_fetch = ->(_) { raise "Requested an excluded link" }
  raise "Missing exception" unless LinkAudit.check(url, never_fetch, except: exceptions) == :excepted

  missing = ->(_) { Net::HTTPNotFound.new("1.1", "404", "Not Found") }
  ["#{url}?v=2", "#{url}.other"].each do |other|
    raise "Exception matched a different destination" unless LinkAudit.check(other, missing, except: exceptions) == "404"
  end
  redirect_to_exception = ->(uri) { uri.path == "/moved" ? redirect(url) : never_fetch.call(uri) }
  result = LinkAudit.check("https://external.example/moved", redirect_to_exception, except: exceptions)
  raise "Redirect followed to excluded link" unless result == :skipped

  results = LinkAudit.audit([url], except: exceptions)
  report = StringIO.new
  LinkAudit.report({ url => ["posts/hhc-2022-web-ring-walkthrough/"] }, results, except: exceptions, output: report)
  raise "Incorrect exception summary" unless report.string.include?("0 likely missing · 0 need review · 0 skipped · 1 exception")
  raise "Missing exception reason" unless report.string.include?("Retired challenge download")

  File.write(file, %("#{url}": ""\n))
  begin
    LinkAudit.exceptions(file)
    raise "Accepted an empty reason"
  rescue ArgumentError
    # The configuration must include a reason for every entry.
  end
end

puts "External link audit tests passed."
