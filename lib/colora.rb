# frozen_string_literal: true

# Colora colorizes output to the terminal.
module Colora
  VERSION = '1.0.261207'

  # Colora::Error for raised exceptions in Colora.
  # Anything else is a bug.
  class Error < RuntimeError
  end

  def self.parse_argv(help)
    require 'help_parser'
    HelpParser.map(:on, :off, map: lambda { Regexp.new(it) })
    HelpParser.float(:fuzzy)
    HelpParser[VERSION, help]
  end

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
end
