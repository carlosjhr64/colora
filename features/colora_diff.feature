@colora_diff
Feature: Testing colora diff output

  Background:
    * Given command "./bin/colora"
      
  Scenario: Diff files a and b
    * Given option "--diff ./features/fixtures/a.txt ./features/fixtures/b.txt"
    * When we run command
    * Then stdout is fixture 'ab.diff'
