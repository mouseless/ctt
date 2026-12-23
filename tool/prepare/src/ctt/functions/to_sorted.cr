module Ctt::Functions
  struct ToSorted
    include ListItems

    def check(call : Declarations::Value, checking : Checking) : Nil
      list, key = call.args
      check_list(call, checking)
      item = list.given(checking).try(&.item) || Given.either

      keyed = checking.copy_with(item: item)
      Functions.check(key, keyed)
      Functions.check_sort_key(call, key, keyed)
    end

    def arguments : Range(Int32, Int32)
      2..2
    end
  end
end
