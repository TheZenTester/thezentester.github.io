# frozen_string_literal: true

require 'cgi'

module Writing
  class Markdown
    CALLOUT = /^ {0,3}>[ \t]*\[!([\w-]+)\]([+-]?)[ \t]*(.*)$/i
    STYLES = {
      'tip' => %w[tip hint important success check done],
      'warning' => %w[warning caution attention question help faq],
      'danger' => %w[danger error failure fail missing bug],
      'example' => %w[example quote cite]
    }.freeze
    # Capture code spans before embeds so documentation examples stay literal.
    INLINE = %r{
      (?<ticks>`+).*?\k<ticks>
      | (?<comment>%%)
      | !\[\[(?<wiki>[^\]\n]+)\]\]
      | !\[(?<alt>[^\]\n]*)\]\((?<src><[^>]+>|(?:[^()\n]|\([^()\n]*\))+)\)
    }x

    def initialize(images, check: nil, offset: 0)
      @images = images
      @check = check
      @line = offset
    end

    def convert(text)
      result = blocks(text.lines)
      raise Error, 'Unclosed Obsidian %% comment.' if @comment
      result
    end

    private

    def blocks(lines)
      out = +''
      until lines.empty?
        line = lines.shift
        @line += 1
        if !@comment && (start = line.match(/^ {0,3}(`{3,}|~{3,})/))
          marker = start[1]
          fence = /^ {0,3}#{marker[0]}{#{marker.size},}\s*$/
          code = []
          code << lines.shift until lines.empty? || lines.first.match?(fence)
          closing = lines.shift
          @check&.code(@line, start.post_match.strip, code, closing, lines)
          @line += code.length + (closing ? 1 : 0)
          out << line << code.join << closing.to_s
        elsif !@comment && (header = line.match(CALLOUT))
          body = []
          while lines.first&.match?(/^ {0,3}>/)
            body << lines.shift.sub(/^ {0,3}> ?/, '')
          end
          out << callout(*header.captures, blocks(body))
        elsif line.start_with?('    ', "\t") && !@comment
          out << line
        else
          rendered = inline(line)
          @check&.prose(@line, rendered)
          out << rendered
        end
      end
      out
    end

    def callout(type, fold, title, body)
      style = STYLES.find { |_, names| names.include?(type.downcase) }&.first || 'info'
      heading = CGI.escapeHTML(title.strip.empty? ? type.capitalize : title.strip)
      tag, label = fold.empty? ? %w[div p] : %w[details summary]
      open = fold == '+' ? ' open' : ''
      <<~HTML

        <#{tag} class="zt-callout zt-#{style}"#{open} markdown="1">
        <#{label} class="zt-callout-title">#{heading}</#{label}>

        #{body}
        </#{tag}>

      HTML
    end

    def inline(line)
      out = +''
      offset = 0
      line.scan(INLINE) do
        token = Regexp.last_match
        out << line[offset...token.begin(0)] unless @comment
        offset = token.end(0)
        if token[:comment]
          @comment = !@comment
        elsif !@comment
          out << (token[:ticks] ? token[0] : embed(token))
        end
      end
      out << line[offset..] unless @comment
      out
    end

    def embed(token)
      if token[:wiki]
        src, alt = token[:wiki].split('|', 2)
        alt ||= ''
      else
        src = token[:src].delete_prefix('<').delete_suffix('>')
        alt = token[:alt]
      end
      # Obsidian accepts both ![[name|600]] and ![Description|600](...).
      size = alt.match(/(?:\A|\|)(\d+)(?:x(\d+))?\z/)
      alt = alt[0...size.begin(0)] if size
      @check&.image(@line, src, alt)
      file = @images.export(src, alt)
      image = "![#{alt}](#{file})"
      return image unless size

      height = size[2] ? %( height="#{size[2]}") : ''
      %(#{image}{: width="#{size[1]}"#{height} })
    end
  end
end
