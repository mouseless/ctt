module Ctt::Trees
  class RefIndex(T)
    @found = {} of String => T?
    @children = {} of UInt64 => Hash(String, T)

    def initialize(@root : T)
    end

    def []?(ref_id : String) : T?
      @found.fetch(ref_id) { @found[ref_id] = find(ref_id) }
    end

    private def find(ref_id : String) : T?
      Id.parts(ref_id).reduce(@root) do |owner, part|
        children(owner)[Id.unquoted(part) || return]? || return
      end
    end

    private def children(owner : T) : Hash(String, T)
      @children[owner.object_id] ||= owner.children.index_by(&.id.text)
    end
  end
end
