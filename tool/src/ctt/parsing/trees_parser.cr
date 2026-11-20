require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  # An at-rule's trees, `@import` and `@export` alike: a tree's name and its
  # entries, or a block of them, each with its own; the target tree's are
  # skipped, as it isn't built yet. The at-rule reads the entries.
  class TreesParser
    include RegisteredParser
    include TokenNonterminals

    # The block reads a source tree's entries, given the at-rule and where
    # its tree starts.
    def parse(& : Token, Position -> Array(T)) : Array(T) forall T
      at_rule = cursor.advance
      return tree(at_rule, at_rule.position) { |at| yield at_rule, at } unless cursor.current.kind.left_brace?

      open = cursor.advance
      recovery.collected(open) do
        tree(at_rule, cursor.current.position) { |at| yield at_rule, at }
      end.flatten
    end

    # A skipped target is warned `at` the at-rule, or in a block at its name.
    private def tree(at_rule : Token, at : Position, & : Position -> Array(T)) : Array(T) forall T
      return yield at unless read_tree_name.text == TARGET

      recovery.skipped(at, "#{at_rule.text} #{TARGET}")
      cursor.skip_statement

      [] of T
    end
  end
end
