@colora_file
Feature: Testing colora diff output

  Background:
    * Given command "./bin/colora"
      
  Scenario: Markdown file
    * Given option "./features/fixtures/Text.md"
    * When we run command
    * Then stdout is fixture 'ColoredText.md'

  Scenario: Markdown file section
    * Given option "--on='^def' --off='^```' ./features/fixtures/Text.md"
    * When we run command
    * Then stdout is fixture 'ColoredTextCode.md'
