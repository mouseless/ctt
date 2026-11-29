module Ctt::Trees
  class Node
    def named?(ref_id : String) : Bool
      ref_id == self.ref_id || named_by?(Id.parts(ref_id))
    end

    protected def named_by?(parts : Array(String)) : Bool
      return false unless id.written?(parts.last)

      owner = self.owner
      return parts.size == 1 if owner.nil? || owner.root?

      parts.size > 1 && owner.named_by?(parts[0...-1])
    end
  end
end
