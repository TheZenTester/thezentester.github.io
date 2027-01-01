# frozen_string_literal: true

require 'fileutils'
require 'yaml'
require_relative 'images'
require_relative 'markdown'

module Writing
  class Error < StandardError; end

  def self.slugify(text)
    text.unicode_normalize(:nfkd).gsub(/\p{Mn}|['’]/, '').downcase.scan(/[a-z0-9]+/).join('-')
  end

  class Draft
    attr_reader :slug, :folder, :media, :files

    def initialize(slug)
      raise Error, 'Use a slug with letters, numbers and single hyphens.' unless slug.match?(/\A[a-z0-9]+(-[a-z0-9]+)*\z/)

      @slug = slug
      @folder = "_writing/Drafts/#{slug}"
      @media = "assets/img/posts/#{slug}"
      raise Error, "Already published: #{slug}" if Dir.glob("_posts/????-??-??-#{slug}.*").any? || File.exist?(media)
      raise Error, "Unexpected symlink: #{folder}" if File.symlink?(folder)
    end

    def convert(root, date: nil, check: nil)
      notes = Dir.glob("#{folder}/*.md")
      raise Error, "Expected one Markdown note in #{folder}" unless notes.one? && !File.symlink?(notes.first)

      parts = File.read(notes.first).match(/\A---\r?\n(.*?)^---[ \t]*\r?\n(.*)\z/m)
      raise Error, 'Expected YAML properties between two --- lines.' unless parts
      data = YAML.safe_load(parts[1])
      raise Error, 'Add a title in Properties.' unless data.is_a?(Hash) && !data['title'].to_s.strip.empty?
      images = Images.new(folder, File.join(root, media), cache: date.nil?)
      # Only export public fields. Obsidian properties can contain private notes.
      fields = {
        'title' => data['title'], 'author' => 'thezentester', 'slug' => slug,
        'categories' => Array(data['categories']), 'tags' => Array(data['topics'] || data['tags']),
        'render_with_liquid' => false, 'media_subpath' => "/#{media}"
      }
      fields['date'] = date.strftime('%F %T %z') if date
      fields['description'] = data['description'] unless data['description'].to_s.strip.empty?
      cover = data['image'].to_s.strip
      check&.properties(fields, cover)
      fields['image'] = images.export(cover, 'cover') unless cover.empty?
      body = Markdown.new(images, check: check, offset: parts[1].count("\n") + 2).convert(parts[2])
      raise Error, 'Add some content before promotion.' if date && body.strip.empty?
      @files = images.files
      images.report_unused if date
      "#{YAML.dump(fields)}---\n#{body}"
    end
  end
end
