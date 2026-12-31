# frozen_string_literal: true

require_relative '../writing/draft'

# Only tools/drafts.yml loads this hook. Re-run the same export on every save.
Jekyll::Hooks.register :site, :post_read do |site|
  next unless site.show_drafts && Jekyll.env == 'development'

  cache = '.jekyll-cache/writing'
  FileUtils.mkdir_p(cache)
  Dir.glob('_writing/Drafts/*').select { |path| File.directory?(path) }.each do |folder|
    draft = Writing::Draft.new(File.basename(folder))
    markdown = draft.convert(cache)
    path = File.expand_path("#{cache}/#{draft.slug}.md")
    File.write(path, markdown)
    doc = Jekyll::Document.new(path, site: site, collection: site.posts)
    doc.data['categories'] = [] # The cache path isn't a category.
    doc.data['date'] = site.time # A newly generated file can be newer than the build.
    doc.read
    site.posts.docs << doc
    draft.files.each do |file|
      site.static_files << Jekyll::StaticFile.new(site, cache, draft.media, file)
    end
  rescue Writing::Error, Psych::Exception, SystemCallError => e
    Jekyll.logger.warn "Skipping #{folder}:", e.message
  end
  site.posts.docs.sort!
end
