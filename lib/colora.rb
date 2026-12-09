# frozen_string_literal: true

# Colora colorizes output to the terminal.
module Colora
  ROOT = File.expand_path('..', __dir__)
  VERSION = '2.0.261209'

  # Colora::Error for raised exceptions in Colora.
  # Anything else is a bug.
  class Error < RuntimeError
  end

  def self.parse_argv(help)
    require 'help_parser'
    HelpParser.map(:on, :off, map: -> { compile_regexp(it) })
    HelpParser.float(:fuzzy)
    HelpParser[VERSION, help]
  end

  def self.compile_regexp(pattern)
    Regexp.new(pattern)
  rescue RegexpError
    raise Error, "Invalid regexp: #{pattern}"
  end
  private_class_method :compile_regexp

  # Colora.run(options)
  # :reek:TooManyStatements
  def self.run(options = nil)
    require_relative 'colora/requires'
    Config.configure(options)
    Lines.new.each do |line|
      line.gsub!("\t", '⇥') if Config.tab # UTF-8
      puts line # Puts Colora::Lines
    end
  end

  def self.man
    path = File.join(Colora::ROOT, 'man/colora.1')
    if $stdout.tty? && File.file?(path)
      exec('man', '-l', path)
    else
      path = File.join(Colora::ROOT, 'man/colora.md')
      puts File.read(path) if File.exist?(path)
    end
  end
end
