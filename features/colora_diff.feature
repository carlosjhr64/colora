@colora_diff
Feature: Testing colora diff output

  Background:
    * Given command "diff -u ./features/fixtures/a.txt ./features/fixtures/b.txt | ./bin/colora"
      
  Scenario: No options
    * When we run command
    * Then stdout is fixture 'ab.diff'
