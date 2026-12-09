# frozen_string_literal: true

# Colora namespace
module Colora
  # Lines namespace
  # :reek:InstanceVariableAssumption
  class Lines
    plugins.push :diff

    # Format a diff line (header/context String or parsed diff Array).
    def diff(line)
      Diff.new(@styler).format(line)
    end
  end

  # Formats diff lines (header/context Strings and parsed diff Arrays).
  # rubocop:disable-next Style/ClassAndModuleChildren
  class Lines::Diff
    CODE_COLORS = {
      removed: {
        'd' => %i[comment dupcomment replaced],
        '-' => %i[comment dupcode dupcomment deleted],
        default: %i[comment dupcode dupcomment replaced]
      },
      added: {
        'd' => %i[code comment dupcomment duplicated],
        '+' => %i[comment dupcode dupcomment inserted],
        'e' => %i[comment dupcode dupcomment edited],
        default: %i[code comment dupcode dupcomment touched]
      }
    }.freeze

    COMMENT_COLORS = {
      removed: {
        'd' => %i[code dupcode replaced],
        '-' => %i[code dupcode dupcomment deleted],
        default: %i[code dupcode dupcomment replaced]
      },
      added: {
        'd' => %i[code comment dupcode duplicated],
        '+' => %i[code dupcode dupcomment inserted],
        'e' => %i[code dupcode dupcomment edited],
        default: %i[code dupcode dupcomment touched]
      }
    }.freeze

    MARKER_COLORS = {
      removed: :deleted,
      added: :inserted
    }.freeze

    KINDS = {
      '-' => :removed, '<' => :removed,
      '+' => :added, '>' => :added
    }.freeze

    FLAGS = {
      removed: ['-', '- ', '< '],
      added: ['+', '+ ', '> ']
    }.freeze

    def initialize(styler)
      @styler = styler
    end

    def format(line)
      line.is_a?(String) ? format_string(line) : format_entry(line)
    end

    private

    def format_header(line)
      @styler.lang_by_filename(line[%r{\A[-+]{3} ([\w./]\S*)}, 1])
      @styler.format(line, :bold)
    end

    def format_string(line)
      case line
      when '-', '<' then @styler.format(line, Config.deleted)
      when '+', '>' then @styler.format(line, Config.inserted)
      when %r{\A[-+]{3} ([\w./]\S*)} then format_header(line)
      else format_other(line)
      end
    end

    def format_other(line)
      shebang = line.match?(/\A\s*#!/)
      @styler.lang_by_source(line) if shebang
      return if Config.quiet

      if !shebang && line.start_with?(' ')
        @styler.format(" #{line}", Config.context)
      else
        @styler.format(line)
      end
    end

    def format_entry(line)
      marker, code_pair, comment_pair = line
      kind = KINDS[marker]
      return unless kind

      code_flag, code = code_pair
      [
        format_flag(kind, code_flag),
        format_part(code || '', CODE_COLORS[kind], code_flag),
        format_comment(kind, comment_pair)
      ].join
    end

    def format_flag(kind, code_flag)
      unchanged, normal, changed = FLAGS[kind]
      prefix = [unchanged, nil].include?(code_flag) ? normal : changed
      @styler.format(prefix, Config[MARKER_COLORS[kind]])
    end

    def format_part(text, by_flag, flag)
      keys = by_flag.values_at(flag, :default).compact.first
      @styler.format(text, Config.get(*keys))
    end

    def format_comment(kind, comment_pair)
      flag, comment = comment_pair
      return '' unless comment && !comment.empty?

      format_part(comment, COMMENT_COLORS[kind], flag)
    end
  end
  Lines.private_constant :Diff
end
