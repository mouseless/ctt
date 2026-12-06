require "../diagnostics/errors"

module Ctt::CrossLinks
  module DanglingRefWarning
    CODE = "dangling-ref"

    def self.at(at : Position | String, attribute : String, ref_id : String) : Diagnostics::Diagnostic
      problem = "'#{attribute}' names no node, '#{ref_id}', so it's dropped"
      warning = Diagnostics::Diagnostic::SEVERITY_WARNING
      return Diagnostics::Diagnostic.new(CODE, at, nil, nil, warning, problem) if at.is_a?(String)

      Diagnostics::Diagnostic.at(at, warning, problem, code: CODE)
    end
  end

  include ErrorMacros

  located_error RelationConflictError, attribute : String, node : Trees::Node, target : Trees::Node,
    opposite : String, named : Trees::Node,
    message: "'#{attribute}' of '#{node.shown_ref_id}' reaches '#{target.shown_ref_id}', " \
             "whose '#{opposite}' names '#{named.shown_ref_id}'"
  located_error WrongNodeTypeError, attribute : String, node_type : String, node : Trees::Node,
    message: "'#{attribute}' takes #{node_type.naming.article}, " \
             "not #{node.node_type.keyword} '#{node.shown_ref_id}'"
end
