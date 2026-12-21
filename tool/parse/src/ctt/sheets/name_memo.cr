module Ctt::Sheets
  class NameMemo(T, N)
    @names = StaticArray(String?, N).new(nil)
    @held = StaticArray(T?, N).new(nil)

    def fetch(name : String, & : -> T) : T
      at = (name.object_id >> 4) & (N - 1)
      return @held[at].as(T) if @names[at].same?(name)

      found = yield
      @names[at] = name
      @held[at] = found

      found
    end
  end
end
