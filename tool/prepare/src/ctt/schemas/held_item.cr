module Ctt::Schemas
  record HeldItem, value : Trees::Value, node_type : NodeType?, key : String?, index : Int32? do
    def object : Hash(String, Trees::Value)?
      value.as_h? if node_type
    end

    def place : Int32
      index || 0
    end
  end
end
