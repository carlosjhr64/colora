# frozen_string_literal: true

# Colora namespace.
module Colora
  # Data class for processing git-diff lines.
  class Data
    attr_reader :lines

    def initialize(lines)
      @codes = {}
      @comments = {}
      parsed = lines.map { pre_process(it) }
      @edits = EditMatcher.new(@codes).edits
      @lines = parsed.map { it.is_a?(Array) ? annotate(it) : it }
    end

    private

    def tag_comment(comment)
      return unless comment

      [@comments[comment.strip], comment]
    end

    def annotate(entry)
      flag, code, comment = entry
      [flag, tag_code(code), tag_comment(comment)]
    end

    def tag_code(code)
      return unless code

      trimmed = code.strip
      [@edits.include?(trimmed) ? 'e' : @codes[trimmed], code]
    end

    def pre_process(line)
      Parser.diff_entry?(line) ? flag_code_comment(line) : line
    end

    def flag_code_comment(line)
      flag, code, comment = Parser.split(line)
      Parser.update(@codes, code, flag) if code
      Parser.update(@comments, comment, flag) if comment
      [flag, code, comment]
    end
  end

  # Diff line classification, splitting, and flag tracking.
  # rubocop:disable-next Style/ClassAndModuleChildren
  module Data::Parser
    SIDE_COMMENT = %r{\A(.*?)(\s*#[^`'")/\}\]]*)\z}
    SKIP_EXACT = ['', '+', '-', '---'].freeze
    HEADER_LINE = %r{\A[-+]{3} [\w./]}
    SIDE = { '-' => '-', '<' => '-', '+' => '+', '>' => '+' }.freeze

    def self.diff_entry?(line)
      trimmed = line.rstrip
      return false if SKIP_EXACT.include?(trimmed)
      return false if trimmed.match?(HEADER_LINE)

      trimmed.match?(/\A[-+<>]/)
    end

    def self.update(hash, key, flag)
      trimmed = key.strip
      side = SIDE.fetch(flag, flag)
      hash[trimmed] = next_flag(hash[trimmed], side)
    end

    def self.split(line)
      flag = line[0]
      body = line[1..]
      if body.match?(/\A\s*#/)
        [flag, nil, body]
      elsif (match = SIDE_COMMENT.match(body))
        [flag, match[1], match[2]]
      else
        [flag, body, nil]
      end
    end

    def self.next_flag(existing, flag)
      return flag unless existing
      return 'd' if ['d', 't', flag].include?(existing)

      't'
    end
    private_class_method :next_flag
  end
  Data.private_constant :Parser

  # Pairs similar removed and added code lines via Jaro-Winkler distance.
  # rubocop:disable-next Style/ClassAndModuleChildren
  class Data::EditMatcher
    def initialize(codes)
      @codes = codes
      @edits = Set.new
      # Pure implementation required for UTF-8 strings.
      @jarrow = FuzzyStringMatch::JaroWinkler.create(:pure)
    end

    def edits
      scored_pairs.sort_by(&:last).reverse_each do |left, right, _|
        next if @edits.include?(left) || @edits.include?(right)

        @edits.merge([left, right])
      end
      @edits
    end

    private

    def select_codes(markers)
      @codes.select { |_, flag| markers.include?(flag) }.keys
    end

    def scored_pairs
      short, long = [select_codes('-<'), select_codes('+>')].sort_by(&:length)
      short.product(long).filter_map do |left, right|
        distance = @jarrow.getDistance(left, right)
        [left, right, distance] if distance > Config.fuzzy
      end
    end
  end
  Data.private_constant :EditMatcher
end
