module Ctt::Trees
  class Node
    def named?(ref_id : String) : Bool
      return true if ref_id == self.ref_id

      rest, own = Id.split_last(ref_id)
      return false unless id.written?(own)

      owner = self.owner
      return rest.nil? if owner.nil? || owner.root?

      !rest.nil? && owner.named?(rest)
    end
  end
end
