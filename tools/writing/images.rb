# frozen_string_literal: true

require 'digest'
require 'open3'
require 'uri'

module Writing
  class Images
    def initialize(folder, output, cache: false)
      @folder = folder
      @output = output
      @cache = cache
      @used = {}
    end

    def files
      @used.values
    end

    def export(reference, label)
      return reference if reference.match?(%r{\Ahttps?://}i)

      name = URI::DEFAULT_PARSER.unescape(reference).delete_prefix('./').delete_prefix('attachments/')
      path = "#{@folder}/attachments/#{name}"
      if name.include?('/') || name.include?("\0") || File.symlink?(File.dirname(path)) || File.symlink?(path) || !File.file?(path)
        raise Error, "Missing or unsafe attachment: #{reference}. Check #{@folder}/attachments/."
      end
      return @used[path] if @used.key?(path)

      ext = File.extname(name).downcase.delete_prefix('.')
      raise Error, "Unsupported image: #{name}" unless %w[png jpg jpeg webp gif].include?(ext)

      description = Writing.slugify(label).slice(0, 60).delete_suffix('-')
      description = File.basename(@folder) if description.empty? || description.start_with?('pasted-image-')
      output_ext = ext == 'gif' ? 'gif' : 'webp'
      file = format('%02d-%s.%s', @used.size + 1, description, output_ext)
      FileUtils.mkdir_p(@output)
      optimize(path, ext, File.join(@output, file))
      @used[path] = file
    end

    def report_unused
      unused = Dir.glob("#{@folder}/attachments/*") - @used.keys
      puts "Left #{unused.size} unused attachment(s) in the vault." unless unused.empty?
    end

    private

    def optimize(path, format, target)
      # Reuse the sanitized preview copy while editing text. Promotion uses a fresh stage.
      input = File.binread(path)
      digest = Digest::SHA256.hexdigest(input) if @cache
      stamp = "#{target}.sha256"
      return if @cache && File.file?(target) && File.file?(stamp) && File.read(stamp) == digest

      options = if format == 'gif'
                  %w[-coalesce -strip -layers Optimize gif:-]
                else
                  %w[-auto-orient -strip -define webp:lossless=true -quality 80 webp:-]
                end
      # Explicit decoder and stdin keep attachment names out of ImageMagick's path syntax.
      result, error, status = Open3.capture3('convert', "#{format}:-", *options, stdin_data: input, binmode: true)
      raise Error, "Could not convert #{path}: #{error}" unless status.success? && !result.empty?

      File.binwrite(target, result)
      File.write(stamp, digest) if @cache
    end
  end
end
