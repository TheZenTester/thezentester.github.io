# frozen_string_literal: true

require 'tmpdir'
require_relative 'draft'

module Writing
  # Review the same source lines used by the exporter. Never fetch draft URLs.
  class Check
    SHARE_PAGE = %r{\Ahttps?://(?:www\.)?(?:tenor\.com/|giphy\.com/gifs/)}i
    ATTRIBUTES = /^\s*\{:\s*.*\b(?:data-commands|data-console|data-label|file)\s*=/

    def run(slug)
      puts "Checking #{slug}"
      @errors = 0
      @notes = 0
      draft = Draft.new(slug)
      Dir.mktmpdir('post-check-') do |stage|
        draft.convert(stage, date: Time.now, check: self)
      end
      puts "  #{draft.files.length} local image(s), #{@notes} reminder(s), #{@errors} error(s)."
      @errors.zero?
    rescue Writing::Error, Psych::Exception, SystemCallError => e
      puts "  Error: #{e.message}"
      false
    end

    def properties(fields, cover)
      note('Properties', 'Pick one category for the type of post.') unless fields['categories'].length == 1
      note('Properties', 'Add topics to show tags on the post.') if fields['tags'].empty?
      note('Properties', 'No description. Check the automatic homepage excerpt.') unless fields['description']
      share_page('Cover', cover)
    end

    def prose(line, text)
      if text.match?(%r{<script\b[^>]*\bsrc\s*=\s*["'](?:https?:)?//}i)
        note(line, 'External script in the post. For GIFs, a direct image URL works without JavaScript.')
      end
      if text.match?(/^ {0,3}#\s/) && !@h1
        note(line, 'The title already supplies H1. Use ## for sections in the contents list.')
        @h1 = true
      end
    end

    def image(line, src, alt)
      share_page(line, src)
      note(line, 'Empty image description. Add alt text unless decorative.') if alt.strip.empty?
    end

    def code(line, language, rows, closing, following)
      return error(line, 'Unclosed code fence.') unless closing

      if %w[markdown md].include?(language) && rows.any? { |row| row.match?(/^ {0,3}(`{3,}|~{3,})\w/) }
        note(line, 'The outer Markdown fence displays a literal example. Remove it for a working code window.')
      end
      attrs = following.first.to_s
      if attrs.strip.empty? && following.find { |row| !row.strip.empty? }&.match?(ATTRIBUTES)
        error(line, 'Put the attribute line immediately below the closing fence with no blank line.')
        return
      end
      if attrs.match?(ATTRIBUTES) && !attrs.rstrip.end_with?('}')
        error(line, 'Close the code block settings with }.')
      elsif attrs.match?(ATTRIBUTES) && attrs.include?('data-console') && !attrs.include?('data-commands')
        error(line, 'Mark console inputs with data-commands or use data-label for plain output.')
      elsif attrs.match?(ATTRIBUTES) && attrs.include?('data-commands')
        list = attrs[/\bdata-commands=(["'])(.*?)\1/, 2]
        unless list&.match?(/\A[1-9]\d*(?:, *[1-9]\d*)*\z/) &&
               list.split(',').all? { |n| n.to_i <= rows.length && !rows[n.to_i - 1].strip.empty? }
          return error(line, 'data-commands must list nonblank command lines in this block, e.g. "1,3".')
        end
        if attrs.include?('data-console')
          list.split(',').map(&:to_i).each do |n|
            next if rows[n - 1].match?(/\A[^>\n]*>[ \t]+\S/)

            note(line + n, 'Expected a console prompt ending in > and a space. Check the copy preview.')
          end
        end
      elsif %w[bash sh shell powershell ps1 pwsh].include?(language) && !attrs.match?(ATTRIBUTES)
        note(line, 'Copy includes the entire block. For a transcript, mark the input lines with data-commands.')
      elsif language.empty?
        note(line, 'Choose a language for highlighting or use text for plain output.')
      end
    end

    private

    def share_page(at, url)
      error(at, 'GIF share page. Use a direct media URL or an attachment.') if url.match?(SHARE_PAGE)
    end

    def note(at, message)
      @notes += 1
      puts "  #{at} • #{message}"
    end

    def error(at, message)
      @errors += 1
      puts "  #{at} • Error: #{message}"
    end
  end
end
