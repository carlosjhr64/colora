# frozen_string_literal: true

# wile: os `git,diff`

# Colora namespace
module Colora
  # Here we read lines and color each to be yielded out.
  class Lines
    def to_a = @lines

    def each
      @lines.each do |line|
        txt = format_line(line)
        next if @filter.filtered?(line)

        yield txt if txt
      end
      @styler.reset_all
    end

    def self.plugins
      @plugins ||= []
    end

    def initialize
      raw_lines = Source.read_lines
      lexer = Source.guess_lexer(raw_lines[0])
      @tag = lexer.tag.to_sym
      @lines = @tag == :diff ? Data.new(raw_lines).lines : raw_lines
      @styler = Styler.new(Source.formatter, lexer, Source.default_lang)
      @filter = Filter.new
    end

    private

    def format_line(line)
      Lines.plugins.include?(@tag) ? send(@tag, line) : @styler.format(line)
    end

    def reset_lexer(lang = nil)
      @styler.reset(:lexer, lang)
    end

    def format(line, color = nil)
      @styler.format(line, color)
    end
  end

  # Input reading and Rouge lexer/formatter setup.
  # rubocop:disable-next Style/ClassAndModuleChildren
  module Lines::Source
    def self.default_lang
      Rouge::Lexer.find_fancy(Config.lang)
    end

    def self.formatter
      name = Config.theme
      theme = Rouge::Theme.find(name)
      raise Error, "Unrecognized theme: #{name}" unless theme

      Rouge::Formatters::Terminal256.new(theme.new)
    end

    def self.read_lines
      io = open_io
      lines = io.readlines.map(&:chomp)
      close_io(io)
      lines
    ensure
      io&.close unless io&.closed?
    end

    def self.guess_lexer(first_line)
      return Rouge::Lexers::Diff if Config.mode == :git

      lexer_by_file(Config.file) || lexer_by_source(first_line)
    end

    # category: ioclose

    def self.close_io(io)
      pipe = io.pid
      io.close
      check_pipe_status if pipe
    end
    private_class_method :close_io

    def self.check_pipe_status
      status = $CHILD_STATUS.exitstatus
      return if status&.zero?
      return if status == 1 && Config.mode == :diff

      raise Error, "pipe exit status: #{status}"
    end
    private_class_method :check_pipe_status

    # category: cprivate

    def self.lexer_by_file(file)
      return unless file && !File.extname(file).empty?

      Rouge::Lexer.guess_by_filename(file)
    end
    private_class_method :lexer_by_file

    def self.lexer_by_source(source)
      case source
      when /\A---( #.*)?\z/, /\A# / then Rouge::Lexers::Markdown
      when %r{\A--- [\w./]} then Rouge::Lexers::Diff
      else Rouge::Lexer.guess_by_source(source)
      end
    end
    private_class_method :lexer_by_source

    # Open the input stream for the configured mode.
    # :reek:TooManyStatements
    def self.open_io
      mode = Config.mode
      case mode
      when :git then open_git
      when :diff then IO.popen("diff -u #{Config.afile} #{Config.bfile}")
      when :file then File.open(Config.file)
      when :stdin then $stdin
      else raise Error, "Unrecognized mode: #{mode}"
      end
    end
    private_class_method :open_io

    def self.open_git
      args = "#{Config.commit} -- #{Config.files.join(' ')}"
      warn "git diff #{args}"
      IO.popen("git diff #{args}")
    end
    private_class_method :open_git
  end
  Lines.private_constant :Source

  # Line visibility filter (--on/--off and diff filter flags).
  # rubocop:disable-next Style/ClassAndModuleChildren
  class Lines::Filter
    def initialize
      @on = !Config.on
    end

    def self.quiet_flag?(touched_key, dup_key, flag)
      (Config[touched_key] && [nil, 't'].include?(flag)) ||
        (Config[dup_key] && flag != 'd')
    end
    private_class_method :quiet_flag?

    def self.quiet_filtered?(code_pair, comment_pair)
      quiet_flag?(:code, :dupcode, code_pair&.first) ||
        quiet_flag?(:comment, :dupcomment, comment_pair&.first)
    end
    private_class_method :quiet_filtered?

    def self.filtered_diff?(entry)
      marker, code_pair, comment_pair = entry
      return true if Config.in && '-<'.include?(marker)
      return true if Config.out && '+>'.include?(marker)

      Config.quiet && quiet_filtered?(code_pair, comment_pair)
    end

    def filtered?(line)
      if line.is_a?(String)
        toggle(line)
        return !@on
      end
      return true unless @on

      self.class.filtered_diff?(line)
    end

    private

    def toggle(line)
      @on = @on ? !Config.off&.match?(line) : Config.on&.match?(line)
    end
  end
  Lines.private_constant :Filter

  # Active Rouge lexer/language state and line formatter.
  # rubocop:disable-next Style/ClassAndModuleChildren
  class Lines::Styler
    def initialize(formatter, lexer, lang)
      @formatter = formatter
      @orig = { lexer: lexer, lang: lang }
      @current = @orig.dup
    end

    def lang_by_filename(file)
      @current[:lang] = Rouge::Lexer.guess_by_filename(file)
    end

    def lang_by_source(source)
      @current[:lang] = Rouge::Lexer.guess_by_source(source)
    end

    def reset(slot, name = nil)
      @current[slot] = (name && Rouge::Lexer.find_fancy(name)) || @orig[slot]
    end

    def reset_all
      @current = @orig.dup
    end

    def format(line, color = nil)
      return lex(:lexer, line) unless color
      return lex(:lang, line) if color == :lang

      Paint[line, *color]
    end

    private

    def lex(slot, line)
      @formatter.format(@current[slot].lex(line))
    end
  end
  Lines.private_constant :Styler
end
