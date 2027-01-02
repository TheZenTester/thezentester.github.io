# frozen_string_literal: true

require "tmpdir"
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

puts "External link audit tests passed."
