module Bake::Baking
  enum Action
    # A node's own field, `name` here the field's.
    Field
    # A mark, a field given in the build phase.
    Mark
    # A child node in a single attribute, built, renewed or cleared.
    Child
    # A function's call, its arguments the step's value; what it does is
    # the function's (`Step#function`).
    Function
  end

  # One declaration of one rule, placed by its order: `name` is the
  # attribute it gives, `key` what steps sort by. An `auto` step has no
  # value: it's resolved per node when it runs. `via` is the child node a
  # block's declaration edits, by its attribute on the rule's node.
  record Step, rule : Syntax::Rule, declaration : Syntax::Declaration, action : Action, name : String, name_id : Int32,
    value : JSON::Any?, key : Int64, order : String, tier : String?, sequence : Int32, auto : Bool = false,
    via : String? = nil do
    # `exclude()`: takes its values out of a list. TEMP: until a second
    # function, when the standard library gets its own place.
    EXCLUDE = "exclude"

    # The function a `Function` step calls, by name.
    def function : String?
      declaration.value.text if action.function?
    end
  end
end
