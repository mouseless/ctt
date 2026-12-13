module Ctt::Functions
  sheet_error AmbiguousTextError < ::Ctt::Diagnostics::SheetError,
    given : String, attribute : String, names : Array(String),
    message: "#{given.inspect} names two names '#{attribute}' lists, " \
             "#{Ctt::Wording.listed(names, "and")}; spell one exactly" do
    CODE = Attributes::AmbiguousNameError::CODE
  end
  sheet_error KeyTypeError < CallFailedError, call : String, given : String,
    message: "'#{call}' gives a key, which takes text, not #{given}"
  sheet_error MissingItemError, item : String, list : String, node : Trees::Node, moved : String?,
    message: "no item '#{item}' in #{list} on #{Attributes::RequiredMissingError.named(node)}, " \
             "so #{moved ? "'#{moved}' goes last" : "nothing moves"}"
  sheet_error NoKeyError < CallFailedError, call : String, node : Trees::Node, attribute : String?,
    message: "'#{call}' gives no key on #{node.node_type.keyword} '#{node.shown_ref_id}'" \
             "#{attribute.try { |name| ", which has no '#{name}'" }}"
  sheet_error PositionError < CallFailedError, call : String, given : String, node : Trees::Node,
    message: "'#{call}' takes a whole number from 1 as its position, not #{given}, " \
             "on #{node.node_type.keyword} '#{node.shown_ref_id}'"
  sheet_error RangeError < CallFailedError, call : String, given : String, node : Trees::Node,
    message: "'#{call}' takes whole numbers, not #{given}, on #{node.node_type.keyword} '#{node.shown_ref_id}'"
  sheet_error SortKeysError < CallFailedError, call : String, mixed : Array(String),
    message: "'#{call}' sorts by keys mixing #{mixed.first(2).join(" and ")}"
  located_error UnreadTextError < Attributes::TypeMismatchError, call : String, wanted : String, given : String,
    hint : String = "",
    message: "'#{call}' takes #{wanted}, not #{given.inspect}#{hint}"
  sheet_error UnrootedSelectError < CallFailedError, node : Trees::Node,
    message: "'select()' can't start on #{node.node_type.keyword} '#{node.shown_ref_id}', " \
             "a loaded node with no source; start it at :root"
end
