module Ctt::Transforming
  class History
    def rank(rule : Syntax::Rule, name : String) : Int32
      first, first_name = @first_ranks[rule.position]? || return -1
      name_id = name.naming.id
      return first if name_id == first_name

      @later_name_ranks[{rule.position, name_id}]? || first
    end

    def misses(rule : Syntax::Rule, node : Trees::Node) : Array({Int32, Selectors::Miss})?
      @misses[{rule.position, node.index}]?
    end
  end
end
