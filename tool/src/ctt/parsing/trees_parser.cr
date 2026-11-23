require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  class TreesParser
    include RegisteredParser
    include TokenNonterminals

    def parse(& : Token, Position -> Array(T)) : Array(T) forall T
      at_rule = cursor.advance
      return tree(at_rule, at_rule.position) { |at| yield at_rule, at } unless cursor.current.kind.left_brace?

      open = cursor.advance
      recovery.collected(open) do
        tree(at_rule, cursor.current.position) { |at| yield at_rule, at }
      end.flatten
    end

    private def tree(at_rule : Token, at : Position, & : Position -> Array(T)) : Array(T) forall T
      return yield at unless read_tree_name.text == TREE_TARGET

      recovery.skipped(at, "#{at_rule.text} #{TREE_TARGET}")
      cursor.skip_statement

      [] of T
    end
  end
end
