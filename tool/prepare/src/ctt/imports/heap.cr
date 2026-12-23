lib LibGC
  fun expand_hp = GC_expand_hp(bytes : Word) : Int
end

module Ctt::Imports
  record Heap, tree_bytes : Int32 do
    BYTES_PER_TREE_BYTE = 64_u64
    HUGE_PAGES          =     14

    def reserve : Nil
      bytes = tree_bytes * BYTES_PER_TREE_BYTE
      return if bytes <= GC.stats.free_bytes

      LibGC.expand_hp(bytes)
      {% if flag?(:linux) %}
        room = LibGC.malloc_atomic(bytes // 2)
        LibC.madvise(room, bytes, HUGE_PAGES)
        LibGC.free(room)
      {% end %}
    end
  end
end
