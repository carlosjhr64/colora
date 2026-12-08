# frozen_string_literal: true

# wile: os `git`

# Configuration file.
# rubocop:disable-next Metrics/ModuleLength
# :reek:TooManyConstants
module Colora
  MODES = %i[stdin file diff git].freeze
  ARGS = %i[file afile bfile commit files].freeze
  FILTERS = %i[quiet in out code comment dupcode dupcomment].freeze
  OPTIONS = %i[on off tab lang theme fuzzy].freeze
  CODES = %i[context deleted replaced duplicated edited inserted touched].freeze

  Struct.new('Config', :mode, *ARGS, *FILTERS, *OPTIONS, *CODES) do
    def get(*keys)
      keys.each do |key|
        next unless (value = self[key])

        return value
      end
      nil
    end

    def configure(options)
      configure_colors
      configure_mode(options)
      configure_options(options)
    end

    private

    # :reek:TooManyStatements
    def configure_colors
      self.context    = %i[gray default]
      self.deleted    = %i[red default]
      self.replaced   = %i[magenta default]
      self.duplicated = %i[cyan default]
      self.edited     = %i[black default]
      self.inserted   = %i[green default]
      self.touched    = %i[blue default]
    end

    # category: configure_mode

    def get_commit(short, history)
      commit = if short.match?(/\A\d\z/)
                 history[short.to_i]
               else
                 history.find { it.start_with? short }
               end
      raise "Commit not found: #{short}" unless commit

      commit
    end

    def get_commits(cma, cmb)
      history = `git log --format='%h' -n 100`.lines.map(&:chomp)
      cma = get_commit(cma, history) if cma.length < 4
      cmb = get_commit(cmb, history) if cmb && cmb.length < 4
      [cma, cmb]
    end

    def configure_tty
      self.mode = :git
      self.files = []
      self.commit = ''
    end

    def commit_override
      cma, cmb = commit.split(/[:-]/)
      if cma.length < 4 || (cmb && cmb.length < 4)
        cma, cmb = get_commits(cma, cmb)
      end
      self.commit = cmb ? "#{cma} #{cmb}" : cma
    end

    def configure_mode(options)
      if options.git? then configure_git(options)
      elsif options.diff? then configure_diff(options)
      elsif options.file? then configure_file(options)
      elsif $stdin.tty? then configure_tty
      else configure_stdin
      end
    end

    def configure_stdin
      self.mode = :stdin
    end

    # :reek:TooManyStatements
    def configure_git(options)
      self.mode = :git
      self.commit = options.git # Defaulted to 0 by HelpParser
      self.files = options.files || []
      files.each { file_check!(it, dir: true) }
      commit_override
    end

    def configure_file(options)
      self.mode = :file
      file_check!(self.file = options.file)
    end

    def configure_diff(options)
      self.mode = :diff
      file_check!(self.afile = options.afile)
      file_check!(self.bfile = options.bfile)
    end

    # :reek:BooleanParameter
    # :reek:ControlParameter
    def file_check!(filename, dir: false)
      unless File.exist?(filename)
        raise Colora::Error, "Does not exist: #{filename}"
      end
      return if File.file?(filename)
      raise Colora::Error, "Not a file: #{filename}" unless dir
      return if File.directory?(filename)

      raise Colora::Error, "Not a file or directory: #{filename}"
    end

    # category: configure_options

    def configure_options(options)
      configure_defaulted(options)
      self.tab = options.tab?
      self.on = options.on
      self.off = options.off
      configure_filters(options)
    end

    def configure_defaulted(options)
      self.theme = options.theme || 'github'
      self.lang = options.lang || 'ruby'
      self.fuzzy = options.fuzzy || 0.618034
    end

    def configure_filters(options)
      FILTERS.each { self[it] = options.send("#{it}?") }
      filters_overrides
    end

    def filters_overrides
      self.code = context if code
      self.comment = context if comment
      self.dupcode = context if dupcode
      self.dupcomment = context if dupcomment
    end
  end
  Config = Struct::Config.new
end
