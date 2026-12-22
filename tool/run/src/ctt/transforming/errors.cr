module Ctt::Transforming
  include ErrorMacros

  located_error CircularRulesError, attribute : String, node_type : String,
    message: "'#{attribute}' builds #{node_type.naming.article} as the one above it did, without end"
  located_error DeclaredError < Error, node : Trees::Node, said : String,
    message: "#{Attributes::RequiredMissingError.named(node)}: #{said}" do
    CODE = "declared-error"
  end
  located_error MaxDepthReachedError, max_depth : Int32,
    message: "the build goes deeper than #{max_depth} levels",
    hint: Diagnostics::RaiseMaxDepth.new(max_depth * 2)
end
