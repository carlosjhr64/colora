# Colora

* [VERSION 2.0.261209](https://github.com/carlosjhr64/colora/releases)
* [github](https://www.github.com/carlosjhr64/colora)
* [rubygems](https://rubygems.org/gems/colora)

## DESCRIPTION

Colorizes terminal outputs.

Uses `Rouge::Formatters::Terminal256` to theme/color output to the terminal.
Color codes git diff.

## INSTALL
```console
$ gem install colora
```
* Required Ruby version: `>= 4.0`

## SYNOPSIS
```console
$ colora ./README.md     # Color outputs file
$ cat README.md | colora # Colorizing filter
$ colora --git lib       # Git-diff with target
$ colora                 # Git-diff default
$ colora --diff afile bfile # diff files
```
## GIT-DIFF FILTERING

![Demo](img/demo.png)

Colora will color code your git-diff output:

* Deleted: `:red`
* Replaced: `:magenta`
* Inserted: `:green`
* Edited: `:black`
* Moved/Touched: `:blue`
* Duplicated: `:cyan`
* Context: `:gray`

One can choose to filter(via command line options) the diff output to:

* Filter out context lines(quiet)
* Just view in(`+>`) lines
* Just view out(`-<`) lines
* Just view edited code or comments
* Just view duplicated code or comments
* Toggle on/off lines on regexp

Additional features:

* Swap tabs with tab symbol
* Switch to a different theme(as provided by Rouge)
* `colora --git=<\\h+-\\h+>` will run `git-diff` on the given hex digests
* `colora --git=<\\d>` will diff to the nth(zero indexed) back commit

## HELP
```console
$ colora --help #>>
## colora ##
Usage:
  colora [:options+] [<file=FILE>]
  colora :diff [:options+] <afile=FILE> <bfile=FILE>
  colora :git [:options+] [<files=FILE>+]
  colora :man
Options:
  -q --quiet     	 No context
  --in           	 in lines, skip out lines
  --out          	 out lines, skip in lines
  -c --code      	 Show only new(changed) code
  -C --comment   	 Show only new(changed) comments
  -d --dupcode   	 Show only duplicate code
  -D --dupcomment	 Show only duplicate comments
  --on=REGEXP    	 Start showing lines at this regexp
  --off=REGEXP   	 Stop showing lines at this regexp
  -t --tab       	 Swap tab with ⇥ # UTF-8
  --lang=NAME    	 Language being displayed
  --theme=NAME   	 Rouge theme(default: github)
  --fuzzy=FUZZY  	 Fuzzy match threshold (default: 0.618034)
Git:
  --git=COMMIT 0 	 Run git-diff
Diff:
  --diff         	 Run diff
Man:
  --man          	 Get man-page
Types:
  FILE    /\A(\/?[\w.][\w.-]*)+\/?\z/
  COMMIT  /\A[\da-f]+([:-][\da-f]+)?\z/
  NAME    /\A[\d.a-z_]+\z/
  REGEXP  /\A\S+\z/
  FUZZY   /\A0.\d+\z/
Exclusive:
  in out
  code comment dupcode dupcomment
  diff git man lang
## Notes ##
Themes:
base16 base16.dark base16.light base16.monokai base16.monokai.dark
base16.monokai.light base16.solarized base16.solarized.dark
base16.solarized.light bw colorful github github.dark github.light gruvbox
gruvbox.dark gruvbox.light igorpro magritte molokai monokai monokai.sublime
pastie thankful_eyes tulip
```
## LICENSE

Copyright (c) 2026 CarlosJHR64

Permission is hereby granted, free of charge,
to any person obtaining a copy of this software and
associated documentation files (the "Software"),
to deal in the Software without restriction,
including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and
to permit persons to whom the Software is furnished to do so,
subject to the following conditions:

The above copyright notice and this permission notice
shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS",
WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED,
INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM,
DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT,
TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH
THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

## [CREDITS](CREDITS.md)
