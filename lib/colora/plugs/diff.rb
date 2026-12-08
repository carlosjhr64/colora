# frozen_string_literal: true

# Colora namespace
module Colora
  # Lines namespace
  class Lines
    plugins.push :diff

    # Diff formatting helpers.
    module Diff
      CODE_COLORS = {
        removed: {
          '-' => %i[comment deleted],
          default: %i[comment replaced]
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
          '-' => %i[code deleted],
          default: %i[code replaced]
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

      def self.lookup(table, kind, flag)
        by_flag = table[kind]
        Config.get(*by_flag.fetch(flag, by_flag[:default]))
      end
      private_class_method :lookup

      def self.flags(kind, code_flag)
        unchanged, normal, changed = FLAGS[kind]
        [unchanged, nil].include?(code_flag) ? normal : changed
      end

      def self.kind(marker)
        KINDS[marker]
      end

      def self.code_color(kind, flag)
        lookup(CODE_COLORS, kind, flag)
      end

      def self.comment_color(kind, flag)
        lookup(COMMENT_COLORS, kind, flag)
      end

      def self.marker_color(kind)
        Config[MARKER_COLORS[kind]]
      end
    end
    private_constant :Diff

    # Format a diff line (header/context String or parsed diff Array).
    def diff(line)
      line.is_a?(String) ? format_diff_string(line) : format_diff_entry(line)
    end

    private

    def format_diff_entry(line)
      marker, code_pair, comment_pair = line
      kind = Diff.kind(marker)
      return unless kind

      code_flag, code = code_pair
      [
        format(Diff.flags(kind, code_flag), Diff.marker_color(kind)),
        format(code || '', Diff.code_color(kind, code_flag)),
        format_diff_comment(kind, comment_pair)
      ].join
    end

    def format_diff_comment(kind, comment_pair)
      flag, comment = comment_pair
      return '' unless comment && !comment.empty?

      format(comment, Diff.comment_color(kind, flag))
    end

    def format_diff_string(line)
      case line
      when '-', '<' then format(line, Config.deleted)
      when '+', '>' then format(line, Config.inserted)
      when %r{\A[-+]{3} ([\w./]\S*)} then format_diff_header(line)
      else format_diff_other(line)
      end
    end

    def format_diff_header(line)
      reset_lang_by_filename(line[%r{\A[-+]{3} ([\w./]\S*)}, 1])
      format(line, :bold)
    end

    def format_diff_other(line)
      shebang = line.match?(/\A\s*#!/)
      reset_lang_by_source(line) if shebang
      return if Config.quiet

      if !shebang && line.start_with?(' ')
        format(" #{line}", Config.context)
      else
        format(line)
      end
    end
  end
end
