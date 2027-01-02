# frozen_string_literal: true

require 'fileutils'
require 'json'
require 'minitest/autorun'
require 'open3'
require 'tmpdir'
require_relative 'writing/draft'

class WritingTest < Minitest::Test
  def setup
    @tmp = Dir.mktmpdir
    FileUtils.cp_r(__dir__, @tmp)
    FileUtils.cp(File.expand_path('../_config.yml', __dir__), @tmp)
    @previous = Dir.pwd
    Dir.chdir(@tmp)
    Dir.mkdir('_posts')
    run_post('new', 'Test: My Lab')
    @folder = '_writing/Drafts/test-my-lab'
    @note = "#{@folder}/test-my-lab.md"
    @images = "#{@folder}/attachments"
  end

  def teardown
    Dir.chdir(@previous)
    FileUtils.remove_entry(@tmp)
  end

  def run_post(*args, success: true)
    output, status = Open3.capture2e('./tools/post', *args)
    assert_equal success, status.success?, output
    output
  end

  def test_preview_uses_project_ruby_without_shell_activation
    # Simulate a shell with Ruby on PATH but neither mise nor bundle.
    FileUtils.mkdir_p(%w[bin .local/bin])
    File.symlink(RbConfig.ruby, 'bin/ruby')
    File.symlink('/bin/bash', 'bin/bash')
    File.write('.mise.local.toml', "[tools]\nruby = \"3.3\"\n")
    File.write('.local/bin/mise', "#!/bin/bash\necho \"$JEKYLL_ENV $*\"\n")
    File.chmod(0o755, '.local/bin/mise')
    env = { 'HOME' => @tmp, 'PATH' => "#{@tmp}/bin" }
    output, status = Open3.capture2e(env, './tools/post', 'preview')
    assert status.success?, output
    assert_includes output, 'development exec -- bundle exec jekyll serve --config _config.yml,tools/drafts.yml'
    assert_includes run_post('preview', @note, success: false), 'without a path'
  end

  def test_bundler_without_mise
    Dir.mkdir('bin')
    File.symlink('/bin/bash', 'bin/bash')
    env = { 'PATH' => "#{@tmp}/bin" }
    output, status = Open3.capture2e(env, './tools/bundler', '--version')
    assert_equal 127, status.exitstatus
    assert_includes output, 'Bundler (bundle) is missing'
    File.write('bin/bundle', "#!/bin/bash\necho \"$*\"\n")
    File.chmod(0o755, 'bin/bundle')
    output, status = Open3.capture2e(env, './tools/bundler', 'exec', 'htmlproofer')
    assert status.success?, output
    assert_equal "exec htmlproofer\n", output
  end

  def test_suggestions_come_from_post_properties_only
    original = File.read(@note)
    File.write('_posts/2025-01-01-guide.md', <<~POST)
      ---
      date: 2025-01-01 12:00:00 -0800
      categories: [Guides]
      tags: [OSCP, Active Directory]
      ---
      tags: [Ignore this]
    POST
    File.write('_posts/2025-01-02-review.md', "---\ncategories: [Reviews]\ntags: [OSCP]\n---\n")
    run_post('init')
    reference = '_writing/Categories and topics.md'
    fields = YAML.safe_load_file(reference)
    assert_equal %w[Guides Reviews], fields['categories']
    assert_equal ['Active Directory', 'OSCP'], fields['topics']
    assert_equal original, File.read(@note)
    assert_equal [@note], Dir['_writing/Drafts/**/*.md']
    File.write(reference, 'My own note')
    assert_includes run_post('init'), 'Keeping existing'
    assert_equal 'My own note', File.read(reference)
  end

  def test_palette_is_local_and_preserves_appearance_choices
    appearance = '_writing/.obsidian/appearance.json'
    css = '_writing/.obsidian/snippets/zt-03a.css'
    File.write(appearance, '{"theme":"moonstone","showRibbon":false,"enabledCssSnippets":["existing"]}')
    run_post('init')
    config = JSON.parse(File.read(appearance))
    assert_equal 'moonstone', config['theme']
    refute config['showRibbon']
    assert_equal %w[existing zt-03a], config['enabledCssSnippets']
    assert_equal File.read('tools/writing/zt-03a.css'), File.read(css)

    config['enabledCssSnippets'].delete('zt-03a')
    File.write(appearance, JSON.generate(config))
    run_post('init')
    assert_equal config, JSON.parse(File.read(appearance))
  end

  def test_export_and_archive
    file = "#{@images}/Pasted image 1.png"
    assert system('convert', '-size', '80x32', 'xc:navy', '-set', 'comment', 'private-test', file)
    bytes = File.binread(file)
    assert_includes bytes, 'private-test'
    File.write("#{@images}/unused.png", 'private-test')
    File.write(@note, <<~NOTE)
      ---
      title: "Test: My Lab"
      categories: [Guides]
      topics: [Home Lab]
      editor: private-test
      ---
      > [!example]- Expand
      > > [!tip] My tip
      > > ![Lab overview|300](attachments/Pasted%20image%201.png)

      ![[Pasted image 1.png|400x160]]
      ![External](https://example.org/demo.gif)
      %% private-test %%
      `![[inline.png]]`

      ```markdown
      > [!note] Literal
      ![[code.png]]
      ```
    NOTE
    original = File.read(@note)
    preview = Writing::Draft.new('test-my-lab').convert('preview')
    assert_includes run_post('promote', 'test-my-lab'), '1 unused'
    assert_equal ['Home Lab'], YAML.safe_load_file('_writing/Categories and topics.md')['topics']
    article = File.read(Dir['_posts/*.md'].fetch(0))
    assert_equal preview, article.sub(/^date: .*\n/, '')
    assert_includes article, '<details class="zt-callout zt-example"'
    assert_includes article, 'zt-callout zt-tip'
    assert_includes article, 'width="400" height="160"'
    assert_includes article, 'https://example.org/demo.gif'
    assert_includes article, '> [!note] Literal'
    refute_includes article, 'private-test'
    assert_equal ['assets/img/posts/test-my-lab/01-lab-overview.webp'], Dir['assets/**/*'].select { |f| File.file?(f) }
    public_image = Dir['assets/**/*.webp'].first
    refute_includes File.binread(public_image), 'private-test'
    assert_equal '80x32', Open3.capture2('identify', '-format', '%wx%h', public_image).first
    archive = '_writing/Published/test-my-lab'
    assert_equal original, File.read("#{archive}/test-my-lab.md")
    assert_equal bytes, File.binread("#{archive}/attachments/Pasted image 1.png")
    assert File.file?("#{archive}/attachments/unused.png")
    refute Dir.exist?(@folder)
    run_post('promote', 'test-my-lab', success: false)
  end

  def test_check_is_local_and_leaves_drafts_alone
    source = <<~NOTE
      ---
      title: My test
      ---
      %% ![Hidden](missing.png) %%
      > [!tip] Demo
      > ![](https://tenor.com/example.gif)
      ~~~~markdown
      ```python
      ![Literal](missing.png)
      ```
      {: file="hello.py" }
      ~~~~
      ```bash
      pwd
      /test
      ```
      {: data-commands="1,3" }
      <script src="https://example.org/embed.js"></script>
    NOTE
    File.write(@note, source)
    output = run_post('check', success: false)
    assert_includes output, '6 • Error: GIF share page'
    assert_includes output, '6 • Empty image description'
    assert_includes output, '7 • The outer Markdown fence'
    assert_includes output, '13 • Error: data-commands'
    assert_includes output, 'External script'
    assert_includes output, 'Pick one category'
    assert_includes output, 'Add topics'
    assert_equal source, File.read(@note)
    assert_empty Dir['_posts/*', 'assets/**/*', '_writing/Published/*', '.jekyll-cache/*']

    File.write(@note, source.sub('tenor.com', 'media.tenor.com').sub('1,3', '1'))
    assert_includes run_post('check', 'test-my-lab'), '0 error(s)'
    run_post('new', 'Another')
    assert_includes run_post('check', success: false), 'Add some content'
    assert_includes run_post('check', 'test-my-lab'), '0 error(s)'
  end

  def test_pasted_console_prompts
    transcript = File.read(@note) + <<~NOTE
      ```text
      [server] demo> help
      Output
      [server] demo (session) > version
      ```
      {: data-console="Demo" data-commands="1,3" }
    NOTE
    File.write(@note, transcript)
    refute_includes run_post('check'), 'Expected a console prompt'
    assert_includes Writing::Draft.new('test-my-lab').convert('preview'), 'data-console="Demo" data-commands="1,3"'
    File.write(@note, transcript.sub('1,3', '1,2'))
    assert_includes run_post('check'), 'Expected a console prompt'
    File.write(@note, transcript.sub(' data-commands="1,3"', ''))
    assert_includes run_post('check', success: false), 'Mark console inputs'
  end

  def test_check_reports_bad_fences_and_missing_files
    header = File.read(@note)
    File.write(@note, header + "```bash\npwd\n")
    assert_includes run_post('check', success: false), 'Unclosed code fence'
    File.write(@note, File.read(@note) + "```\n\n{: data-commands=\"1\" }\n")
    assert_includes run_post('check', success: false), 'no blank line'
    File.write(@note, header + '![Missing](attachments/missing.gif)')
    assert_includes run_post('check', success: false), 'Missing or unsafe attachment'
  end

  def test_animated_gif_survives_export
    file = "#{@images}/demo.gif"
    assert system('convert', '-size', '12x8', '-delay', '15', 'xc:navy', 'xc:lime', '-loop', '0', file)
    File.write(@note, File.read(@note) + '![Two colors|200](attachments/demo.gif)')
    article = Writing::Draft.new('test-my-lab').convert('preview')
    assert_includes article, '![Two colors](01-two-colors.gif){: width="200" }'
    gif = Dir['preview/**/*.gif'].fetch(0)
    assert_equal '15 15 ', Open3.capture2('identify', '-format', '%T ', gif).first
  end

  def test_invalid_input_does_not_publish
    run_post('new', 'Test My Lab', success: false)
    run_post('promote', '../test-my-lab', success: false)
    run_post('promote', 'test-my-lab', success: false)
    File.symlink(File.expand_path('_config.yml'), "#{@images}/link.png")
    header = File.read(@note)
    ['missing.png', 'link.png', '../other.png', '%2e%2e%2fother.png'].each do |filename|
      File.write(@note, header + "![test](#{filename})")
      assert_includes run_post('promote', 'test-my-lab', success: false), 'Missing or unsafe'
      assert File.file?(@note)
      assert_empty Dir['_posts/*', 'assets/**/*', '_writing/Published/*']
    end
  end
end
