module Ctt::Transforming
  enum Action
    # A node's own field, `name` here the field's.
    Field
    # A mark, a field given in the build phase.
    Mark
    # A child node, built, renewed or cleared, or a list's items, added,
    # emptied or removed.
    Child
    # A function's call, its arguments the step's value; what it does is
    # the function's (`Step#function`).
    Function
    # A ref given the nodes a call selects.
    Ref
  end

  # One declaration of one rule, placed by its order: `name` is the
  # attribute it gives, `key` what steps sort by. An `auto` step has no
  # value: it's resolved per node when it runs. `build`: in the build phase.
  record Step, rule : Syntax::Rule, declaration : Syntax::Declaration, action : Action, name : String, name_id : Int32,
    value : JSON::Any?, key : Int64, order : String, tier : String?, sequence : Int32, auto : Bool = false,
    build : Bool = false do
    # The selectors of its rule's list that match `node`, by index.
    def paths(node : Domain::Node) : Array(Int32)
      rule.selectors.each_index.select { |at| rule.selectors[at].matches?(node) }.to_a
    end

    # The function a `Function` step calls.
    def function : Functions::ListFunction?
      Functions::LISTS[declaration.value.text]? if action.function?
    end
  end
end
