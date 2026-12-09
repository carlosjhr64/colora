@colora_diff
Feature: Testing colora diff output

  Background:
    * Given command "./bin/colora"
      
  Scenario: Diff files a and b
    * Given option "--diff ./features/fixtures/a.txt ./features/fixtures/b.txt"
    * When we run command
    * Then stdout is fixture 'ab.diff'

  Scenario: Diff --quiet --dupcode shows only duplicate code
    * Given fixture link "dup_a.txt"
    * Given fixture link "dup_b.txt"
    * Given option "--diff --quiet --dupcode dup_a.txt dup_b.txt"
    * When we run command
    * Then exit status is "0"
    * Then stdout includes "dup_removed = 30"
    * Then stdout includes "dup_added = 40"
    * Then stdout does not include "puts 'deleted'"
    * Then stdout does not include "xyz = 42"
    * Then stdout does not include "moved_code = 20"
    * Then stdout does not include "# plain added comment"
    * Then stdout does not include "# dup removed comment"
    * Then stdout does not include "# dup added comment"

  Scenario: Diff --quiet --dupcomment shows only duplicate comments
    * Given fixture link "dup_a.txt"
    * Given fixture link "dup_b.txt"
    * Given option "--diff --quiet --dupcomment dup_a.txt dup_b.txt"
    * When we run command
    * Then exit status is "0"
    * Then stdout includes "# dup removed comment"
    * Then stdout includes "# dup added comment"
    * Then stdout does not include "dup_removed = 30"
    * Then stdout does not include "dup_added = 40"
    * Then stdout does not include "# plain added comment"

  Scenario: Diff --dupcode colors only duplicate code
    * Given fixture link "dup_a.txt"
    * Given fixture link "dup_b.txt"
    * Given option "--diff --dupcode dup_a.txt dup_b.txt"
    * When we run command
    * Then exit status is "0"
    * Then stdout matches /\e\[35;49mdup_removed = 30\e\[0m/
    * Then stdout matches /\e\[36;49mdup_added = 40\e\[0m/
    * Then stdout matches /\e\[37;49mputs 'deleted'\e\[0m/
    * Then stdout matches /\e\[37;49mxyz = 42\e\[0m/
    * Then stdout matches /\e\[37;49m# dup removed comment\e\[0m/
    * Then stdout matches /\e\[37;49m# dup added comment\e\[0m/

  Scenario: Diff --dupcomment colors only duplicate comments
    * Given fixture link "dup_a.txt"
    * Given fixture link "dup_b.txt"
    * Given option "--diff --dupcomment dup_a.txt dup_b.txt"
    * When we run command
    * Then exit status is "0"
    * Then stdout matches /\e\[35;49m# dup removed comment\e\[0m/
    * Then stdout matches /\e\[36;49m# dup added comment\e\[0m/
    * Then stdout matches /\e\[37;49mdup_removed = 30\e\[0m/
    * Then stdout matches /\e\[37;49mdup_added = 40\e\[0m/
    * Then stdout matches /\e\[37;49m# plain added comment\e\[0m/
