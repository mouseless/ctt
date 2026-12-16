module Ctt::Attributes
  EMPTY_LIST = Trees::Value.new([] of Trees::Value)
  EMPTY_HASH = Trees::Value.new({} of String => Trees::Value)

  abstract struct CollectionShape
    abstract def collection : Collection
    abstract def empty : Trees::Value?

    def read(value : Trees::Value) : Trees::Value
      value
    end

    def takes_null? : Bool
      false
    end

    def required?(asked : Bool) : Bool
      asked
    end

    def implies_auto(& : -> Nil) : Nil
      yield
    end

    def waits_for_target(& : -> Nil) : Nil
    end
  end

  struct ArrayShape
    def collection : Collection
      Collection::List
    end

    def empty : Trees::Value?
      EMPTY_LIST
    end
  end

  struct PlusShape
    def collection : Collection
      Collection::List
    end

    def empty : Trees::Value?
      nil
    end

    def read(value : Trees::Value) : Trees::Value
      return value if value.as_a?

      Trees::Value.new([value])
    end

    def takes_null? : Bool
      true
    end

    def required?(asked : Bool) : Bool
      false
    end

    def implies_auto(& : -> Nil) : Nil
    end

    def waits_for_target(& : -> Nil) : Nil
      yield
    end
  end

  struct HashShape
    def collection : Collection
      Collection::Hash
    end

    def empty : Trees::Value?
      EMPTY_HASH
    end
  end
end
