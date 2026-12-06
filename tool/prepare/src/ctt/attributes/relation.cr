module Ctt::Attributes
  record Relation,
    role : String?,
    opposite : String?,
    opposite_role : String?,
    at : Position | String do
    def_equals_and_hash @role, @opposite, @opposite_role

    def way_back(name : String) : Relation
      Relation.new(opposite_role, name, role, at)
    end
  end
end
