# frozen_string_literal: true

# wile: os `git`

# Configuration file.
module Colora
  # Runtime configuration struct fields.
  Configuration = Struct.new(
    :mode,
    :file, :afile, :bfile, :commit, :files,
    :quiet, :in, :out, :code, :comment, :dupcode, :dupcomment,
    :on, :off, :tab, :lang, :theme, :fuzzy,
    :context, :deleted, :replaced, :duplicated, :edited, :inserted, :touched
  )

  # Runtime configuration values and CLI option loader.
  class Configuration
    COLORS = {
      context: %i[gray default],
      deleted: %i[red default],
      replaced: %i[magenta default],
      duplicated: %i[cyan default],
      edited: %i[black default],
      inserted: %i[green default],
      touched: %i[blue default]
    }.freeze

    FILTERS = %i[quiet in out code comment dupcode dupcomment].freeze
    OVERRIDE_FILTERS = %i[code comment dupcode dupcomment].freeze

    def get(*keys)
      keys.filter_map { self[it] }.first
    end

    def configure(options)
      # Reset all fields to nil while applying default colors.
      members.each { self[it] = COLORS[it] }
      configure_mode(options)
      configure_options(options)
    end

    private

    def configure_defaulted(options)
      self.theme = options.theme || 'github'
      self.fuzzy = options.fuzzy || 0.618034
    end

    def configure_options(options)
      configure_defaulted(options)
      configure_values(options)
      configure_filters(options)
    end

    def configure_filters(options)
      FILTERS.each { self[it] = options.send("#{it}?") }
      OVERRIDE_FILTERS.each { self[it] = context if self[it] }
    end

    def configure_values(options)
      self.on = options.on
      self.off = options.off
      self.tab = options.tab?
      self.lang = options.lang
    end

    def configure_tty
      self.mode = :git
      self.files = []
      self.commit = ''
    end

    def configure_mode(options)
      if options.git? then configure_git(options)
      elsif options.diff? then configure_diff(options)
      elsif options.file? then configure_file(options)
      elsif $stdin.tty? then configure_tty
      else self.mode = :stdin
      end
    end

    def configure_diff(options)
      self.mode = :diff
      PathCheck.file!(self.afile = options.afile)
      PathCheck.file!(self.bfile = options.bfile)
    end

    def configure_file(options)
      self.mode = :file
      PathCheck.file!(self.file = options.file)
    end

    def configure_git(options)
      self.mode = :git
      self.commit = CommitResolver.resolve(options.git)
      self.files = options.files || []
      files.each { PathCheck.path!(it) }
    end
  end
  private_constant :Configuration

  # Resolves short commit indices or hash prefixes via git log.
  module CommitResolver
    def self.resolve(spec)
      refs = spec.split(/[:-]/)
      refs = expand_refs(refs) if refs.any? { it.length < 4 }
      refs.join(' ')
    end

    def self.expand_refs(refs)
      history = `git log --format='%h' -n 100`.lines.map(&:chomp)
      refs.map { it.length < 4 ? lookup(it, history) : it }
    end
    private_class_method :expand_refs

    def self.lookup(short, history)
      commit = if short.match?(/\A\d\z/)
                 history[short.to_i]
               else
                 history.find { it.start_with?(short) }
               end
      raise Error, "Commit not found: #{short}" unless commit

      commit
    end
    private_class_method :lookup
  end
  private_constant :CommitResolver

  # Validates CLI file and directory arguments.
  module PathCheck
    def self.file!(path)
      raise Error, "Does not exist: #{path}" unless File.exist?(path)
      raise Error, "Not a file: #{path}" unless File.file?(path)
    end

    def self.path!(path)
      raise Error, "Does not exist: #{path}" unless File.exist?(path)
      return if File.file?(path) || File.directory?(path)

      raise Error, "Not a file or directory: #{path}"
    end
  end
  private_constant :PathCheck

  Config = Configuration.new
end
