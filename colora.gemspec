Gem::Specification.new do |s|
  ## INFO ##
  s.name     = 'colora'
  s.version  = '2.0.261208'
  s.homepage = 'https://github.com/carlosjhr64/colora'
  s.author   = 'CarlosJHR64'
  s.email    = 'carlosjhr64@gmail.com'
  s.date     = '2026-12-08'
  s.licenses = ['MIT']
  ## DESCRIPTION ##
  s.summary  = <<~SUMMARY
    Colorizes terminal outputs.
  SUMMARY
  s.description = <<~DESCRIPTION
    Colorizes terminal outputs.

    Uses `Rouge::Formatters::Terminal256` to theme/color output to the terminal.
    Color codes git diff.
  DESCRIPTION
  ## FILES ##
  s.require_paths = ['lib']
  s.files = %w[
    .version
    CREDITS.md
    README.md
    bin/colora
    lib/colora.rb
    lib/colora/configure.rb
    lib/colora/data.rb
    lib/colora/lines.rb
    lib/colora/plugs/diff.rb
    lib/colora/plugs/markdown.rb
    lib/colora/requires.rb
    man/colora.1
    man/colora.md
  ]
  s.executables << 'colora'
  ## REQUIREMENTS ##
  s.add_runtime_dependency 'fuzzy-string-match', '~> 1.0', '>= 1.0.1'
  s.add_runtime_dependency 'help_parser', '~> 10.0', '>= 10.0.261206'
  s.add_runtime_dependency 'ostruct', '~> 0.6', '>= 0.6.3'
  s.add_runtime_dependency 'paint', '~> 2.3', '>= 2.3.0'
  s.add_runtime_dependency 'rouge', '~> 5.1', '>= 5.1.0'
  s.requirements << 'diff: 3.8'
  s.requirements << 'git: 2.39'
  s.required_ruby_version = '~> 4.0', '>= 4.0.0'
end
