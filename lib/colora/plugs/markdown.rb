# frozen_string_literal: true

# Colora namespace
module Colora
  # Lines namespace
  class Lines
    plugins.push :markdown

    # Format a Markdown line, switching lexers on fenced code blocks.
    def markdown(line)
      reset_lexer if line.rstrip == '```'
      formatted = format(line)
      lang = line[/\A```([\w+#.-]+)\s*\z/, 1]
      reset_lexer(lang) if lang
      formatted
    end
  end
end
