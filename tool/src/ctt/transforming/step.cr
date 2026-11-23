module Ctt::Transforming
  enum Action
    Field
    Mark
    Child
    Function
    Ref
    Custom
  end

  record Step, rule : Syntax::Rule, declaration : Syntax::Declaration, action : Action, name : String, name_id : Int32,
    value : JSON::Any?, key : Int64, order : String, tier : String?, sequence : Int32, auto : Bool = false,
    build : Bool = false do
    def paths(node : Domain::Node) : Array(Int32)
      rule.selectors.each_index.select { |at| rule.selectors[at].matches?(node) }.to_a
    end

    def function : Functions::ListFunction?
      Functions.list(declaration.value) if action.function?
    end
  end
end
