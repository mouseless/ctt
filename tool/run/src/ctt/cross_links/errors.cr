module Ctt::CrossLinks
  located_error TooManyNodesError, attribute : String, node_type : String, nodes : Array(Trees::Node),
    message: "'#{attribute}' takes one #{node_type}, not #{nodes.size}: " \
             "#{nodes.join(", ") { |node| "'#{node.shown_ref_id}'" }}"
end
