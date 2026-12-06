require "../diagnostics/errors"

module Ctt::Selectors
  include ErrorMacros

  sheet_error AnyNodeTypeAttributeError < Diagnostics::SheetError,
    attribute : String,
    attributes : Enumerable(String),
    tree : Trees::TreeName? = nil,
    message: "no #{tree.try { |name| "#{name} " }}node type has an attribute " \
             "'#{attribute}'#{attribute.naming.hint(attributes)}" do
    CODE = Attributes::UnknownAttributeError::CODE
  end

  sheet_error ExtensionSelectorError, name : String, held : String,
    message: "'#{name}' is #{held}; '[#{name}]' tests its value"
  sheet_error HeldNodeSelectorError < Diagnostics::SheetError, name : String, held : String, selector : String,
    node_type : String,
    message: "'#{name}' is #{held}; '#{selector}' selects #{node_type.naming.article} that has one" do
    CODE = ExtensionSelectorError::CODE
  end
  located_error MatcherMismatchError < Attributes::TypeMismatchError, name : String, held : String,
    matcher : String, given : String, always : Bool = false,
    message: "'#{name}' is #{held}, so '#{matcher}' #{always ? "always" : "never"} matches #{given}"
  sheet_error NothingToCrossError, name : String, held : String,
    message: "'->' crosses a ref, a relation or the parent; '#{name}' is #{held}"
  sheet_error PlaceAttributeError < Diagnostics::SheetError, place : String, attribute : String,
    message: "'::#{place}' has no attribute '#{attribute}', only '#{Syntax::Declaration::CONTENT}'" do
    CODE = Attributes::UnknownAttributeError::CODE
  end

  sheet_error SelfComparingOperandError, written : String, name : String,
    message: "'#{written}' compares '#{name}' with itself"
  sheet_error SelectorOnValueError, name : String, held : String, list : Bool,
    message: "'#{name}' is #{held}, not #{list ? "nodes" : "a node"}; selectors after it test nothing"
  sheet_error SourceOnlySelectorError, combinator : String,
    message: "'#{combinator}' reads the source only; it can't select a target node"
  sheet_error SourceTypeOnSourceError, node_type : String, written : String,
    message: "write the type as a type selector, '#{node_type}', not '#{written}'"
end
