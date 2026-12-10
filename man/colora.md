# colora

## NAME

colora -- colorize files, stdin, diffs, and git diffs for the terminal

## SYNOPSIS

`colora [OPTIONS] [FILE]`

`colora --diff [OPTIONS] AFILE BFILE`

`colora --git[=COMMIT] [OPTIONS] [FILES...]`

`colora --man`

## DESCRIPTION

**colora** colorizes source files, Markdown, unified diffs, and `git diff`
output for 256-color terminals using Rouge and Paint.

In file and stdin modes, **colora** guesses the language from the filename or
first line (with `# ` treated as Markdown by default, overridable via
`--lang`). Markdown files automatically highlight fenced code blocks according
to each fence's language tag.

In diff and git modes, **colora** splits changed lines into code and inline
comments, classifies each part as deleted, replaced, inserted, edited (using
Jaro-Winkler fuzzy matching), moved/touched, or duplicated, and color-codes
each category.

**colora** always emits ANSI escape codes, even when stdout is redirected or
piped (for example into `less -R` or a file).

## MODES

Mode flags (`--diff`, `--git`, `--man`) must precede other options and are
mutually exclusive with each other and with `--lang`.

- **File mode** (`colora [OPTIONS] FILE`): Highlight `FILE`.
- **Stdin mode** (`cmd | colora [OPTIONS]`): Highlight piped input.
- **Diff mode** (`colora --diff [OPTIONS] AFILE BFILE`): Run `diff -u` on
  `AFILE` and `BFILE` and colorize the diff.
- **Git mode** (`colora --git[=COMMIT] [OPTIONS] [FILES...]`): Run `git diff`
  for `COMMIT` (default `0`, i.e., `HEAD`) and optional paths. Running `colora`
  with no arguments on a TTY also runs `git diff` against the working tree.
- **Man mode** (`colora --man`): Display this manual page.

## OPTIONS

- `-q`, `--quiet`: Omit unchanged context lines in diff output.
- `--in`: Show only incoming (`+`/`>`) diff lines; skip outgoing lines.
- `--out`: Show only outgoing (`-`/`<`) diff lines; skip incoming lines.
- `-c`, `--code`: Highlight only new or changed code (gray out the rest;
  with `--quiet`, hide non-matching lines).
- `-C`, `--comment`: Highlight only new or changed comments.
- `-d`, `--dupcode`: Highlight only duplicate code (with `--quiet`, show only
  duplicate code lines).
- `-D`, `--dupcomment`: Highlight only duplicate comments (with `--quiet`,
  show only duplicate comment lines).
- `--on=REGEXP`: Start showing lines once a line matches `REGEXP`.
- `--off=REGEXP`: Stop showing lines once a line matches `REGEXP`.
- `-t`, `--tab`: Replace tab characters with `⇥` in the output.
- `--lang=NAME`: Force the Rouge lexer in file or stdin mode (exclusive with
  `--diff`, `--git`, `--man`).
- `--theme=NAME`: Select a Rouge color theme (default: `github`).
- `--fuzzy=FUZZY`: Jaro-Winkler similarity threshold (`0.<digits>`) for
  pairing edited lines in diffs (default: `0.618034`).
- `--git[=COMMIT]`: Run `git diff` (default commit: `0`).
- `--diff`: Run `diff -u` on two files.
- `--man`: Display the manual page.
- `-h`, `--help`: Show help summary.
- `-v`, `--version`: Show version number.

Mutually exclusive option groups:

- `--in`, `--out`
- `--code`, `--comment`, `--dupcode`, `--dupcomment`
- `--diff`, `--git`, `--man`, `--lang`

## DIFF COLORS

- **Red** (`- `): Deleted line.
- **Magenta** (`< `): Replaced, edited, moved, or duplicated removed line.
- **Green** (`+ `): Inserted line.
- **Black** (`> `): Edited line (fuzzy-matched to a removed line).
- **Blue** (`> `): Moved or touched line (identical to a removed line).
- **Cyan** (`> `): Duplicated added line.
- **Gray**: Unchanged context (or de-emphasized parts under filter flags).

## COMMIT SPECS

`--git=COMMIT` accepts a single ref or a range separated by `:` or `-`:

- A single digit `0`..`9` indexes into the last 100 commits (`0` is `HEAD`,
  `1` is `HEAD~1`, etc.).
- A short hex prefix (fewer than 4 characters) is resolved against the last
  100 commits in `git log`.
- Longer hex hashes are passed directly to `git diff`.

## THEMES

Available Rouge themes:

`base16`, `base16.dark`, `base16.light`, `base16.monokai`,
`base16.monokai.dark`, `base16.monokai.light`, `base16.solarized`,
`base16.solarized.dark`, `base16.solarized.light`, `bw`, `colorful`,
`github`, `github.dark`, `github.light`, `gruvbox`, `gruvbox.dark`,
`gruvbox.light`, `igorpro`, `magritte`, `molokai`, `monokai`,
`monokai.sublime`, `pastie`, `thankful_eyes`, `tulip`.

## EXIT STATUS

- `0`: Success (or closed output pipe, `EPIPE`).
- `1`: Operational error (`Colora::Error`), such as a missing file, unknown
  commit, invalid regexp, unknown theme/language, or failing `git`/`diff`.
- `64`: Command-line usage error.
- `70`: Unexpected internal error.

## EXAMPLES

Highlight a file with a chosen theme:

```sh
colora --theme=monokai lib/colora.rb
```

Highlight piped Ruby input whose first line is a comment:

```sh
cat lib/colora.rb | colora --lang=ruby
```

Show only a section of a Markdown file:

```sh
colora --on='^def' --off='^```' README.md
```

Colorize a working-tree git diff or a commit range:

```sh
colora
colora --git=1:0 lib/
```

Show only duplicate code in a file diff:

```sh
colora --diff --quiet --dupcode old.rb new.rb
```

## SEE ALSO

`git-diff`(1), `diff`(1), `less`(1), `ruby`(1)
