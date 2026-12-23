require "../error"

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
  sheet_error FamilyPseudoBareError < Diagnostics::UnknownNameError, example : String,
    message: "unknown node type '#{FamilySelector::NAME}'; ':#{FamilySelector::NAME}()' takes a family's name, " \
             "as ':#{FamilySelector::NAME}(#{example})'"
  sheet_error FamilyTypeSelectorError < Diagnostics::UnknownNameError, name : String, written : String,
    message: "unknown node type '#{name}'; '#{name}' is a family: write '#{written}'"
  sheet_error HeldNodeSelectorError < Diagnostics::SheetError, name : String, held : String, selector : String,
    node_type : String,
    message: "'#{name}' is #{held}; '#{selector}' selects #{node_type.naming.article} that has one" do
    CODE = ExtensionSelectorError::CODE
  end
  located_error MatcherMismatchError < Attributes::TypeMismatchError, name : String, held : String,
    matcher : String, given : String, always : Bool = false,
    message: "'#{name}' is #{held}, so '#{matcher}' #{always ? "always" : "never"} matches #{given}"
  sheet_error NoMemberAttributeError < Diagnostics::SheetError, family : String, attribute : String,
    attributes : Enumerable(String),
    message: "no member of #{family} has an attribute '#{attribute}'#{attribute.naming.hint(attributes)}" do
    CODE = Attributes::UnknownAttributeError::CODE
  end
  sheet_error NodeTypeFamilyError < Diagnostics::UnknownNameError, name : String, written : String,
    message: "unknown family '#{name}'; '#{name}' is a node type: write '#{written}'"
  sheet_error NothingToCrossError, name : String, held : String,
    message: "'->' crosses a ref, a relation or the parent; '#{name}' is #{held}"
  sheet_error OtherTreeFamilyError < Diagnostics::UnknownNameError, name : String, kind : String, tree : String,
    written : String,
    message: "unknown #{kind} '#{name}'; '#{name}' is a #{tree} family: write '#{written}'"
  sheet_error PlaceAttributeError < Diagnostics::SheetError, place : String, attribute : String,
    message: "'::#{place}' has no attribute '#{attribute}', only '#{Syntax::Declaration::CONTENT}'" do
    CODE = Attributes::UnknownAttributeError::CODE
  end
  sheet_error SelectorOnValueError, name : String, held : String, list : Bool,
    message: "'#{name}' is #{held}, not #{list ? "nodes" : "a node"}; selectors after it test nothing"
  sheet_error SelfComparingOperandError, written : String, name : String,
    message: "'#{written}' compares '#{name}' with itself"
  sheet_error SourceAnyOnSourceError < Diagnostics::SheetError,
    message: "a source node's own type is read by its type selector; leave out ':#{AnySourceSelector::NAME}'" do
    CODE = SourceTypeOnSourceError::CODE
  end
  sheet_error SourceFamilyOnSourceError < Diagnostics::SheetError, family : String, written : String,
    message: "write the family as '#{family}', not '#{written}'" do
    CODE = SourceTypeOnSourceError::CODE
  end
  sheet_error SourceOnlySelectorError, combinator : String,
    message: "'#{combinator}' reads the source only; it can't select a target node"
  sheet_error SourceTypeOnSourceError, node_type : String, written : String,
    message: "write the type as a type selector, '#{node_type}', not '#{written}'"
  sheet_error BareSourceTypeError < Diagnostics::SheetError, name : String,
    message: "a target's positions count its sources' types; write ':#{name}', not '#{name}'" do
    CODE = SourceOnlySelectorError::CODE
  end
  sheet_error SourceOnlyHasError < Diagnostics::SheetError, called : String, written : String,
    message: "'#{called}' reads the source only; write '#{written}'" do
    CODE = SourceOnlySelectorError::CODE
  end
  sheet_error TargetOnlySelectorError, called : String, written : String,
    message: "'#{called}' reads a target's source; a source node is its own: write '#{written}'"
  sheet_error UnknownFamilyError < Diagnostics::UnknownNameError, name : String, families : Array(String),
    kind : String,
    message: name.naming.unknown_family(families, kind)
end
