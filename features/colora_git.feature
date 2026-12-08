@colora_git
Feature: Testing colora diff output

  Background:
    * Given command "./bin/colora"
      
  Scenario: Code edits: Mostly magenta and black.
    * Given option "--git=256e3a8:5f48ab6 lib/colora/configure.rb"
    * When we run command
    * Then stdout is fixture '256e-5f48.diff'

  Scenario: Method reorder: Magenta and blue.
    * Given option "--git=3c307b6:256e3a8 lib/colora/configure.rb"
    * When we run command
    * Then stdout is fixture '3c30-256e.diff'

  Scenario: Changed comments, code edit and moved code: many colors.
    * Given option "--git=751cb0b:d836e55"
    * When we run command
    * Then stdout is fixture '751c-d836.diff'
