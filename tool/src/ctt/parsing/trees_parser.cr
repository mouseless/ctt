require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  class TreesParser
    include RegisteredParser
    include TokenNonterminals

    def parse(& : Token, Position, Syntax::TreeName -> Array(T)) : Array(T) forall T
      at_rule = cursor.advance
      unless cursor.current.kind.left_brace?
        return tree(at_rule, at_rule.position) { |at, name| yield at_rule, at, name }
      end

      open = cursor.advance
      recovery.collected(open) do
        tree(at_rule, cursor.current.position) { |at, name| yield at_rule, at, name }
      end.flatten
    end

    private def tree(at_rule : Token, at : Position, & : Position, Syntax::TreeName -> Array(T)) : Array(T) forall T
      yield at, Syntax::TreeName.parse(read_tree_name.text)
    end
  end
end
