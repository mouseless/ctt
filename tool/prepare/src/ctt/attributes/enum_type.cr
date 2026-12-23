require "./data_type"

module Ctt::Attributes
  struct EnumType < DataType
    NAME = Schemas::Schema::TYPE_ENUM

    @key : String
    @taken : Set(String)
    @by_kebab : Hash(String, Array(String))

    getter names : Array(String)

    def initialize(@names : Array(String))
      @taken = @names.to_set
      @by_kebab = @names.group_by(&.naming.kebab)
      @key = @names.join('\0')
    end

    def_equals_and_hash @key

    def name : String
      NAME
    end

    def takes?(value : Trees::Value?) : Bool
      value.try(&.as_s?).try { |text| @taken.includes?(text) } || false
    end

    def takes_type?(given : DataType, names : Bool) : Bool
      super || given.as?(EnumType).try { |listed| shares?(listed) } || false
    end

    def empty : Trees::Value?
      nil
    end

    def lists?(name : String) : Bool
      @taken.includes?(name)
    end

    def shares?(other : EnumType) : Bool
      other.names.any? { |name| @taken.includes?(name) }
    end

    def matching(name : String, exact : Bool) : Array(String)
      return @taken.includes?(name) ? [name] : [] of String if exact

      @by_kebab.fetch(name) { [] of String }
    end

    def spelled(value : Syntax::Value) : Syntax::Value
      return value.copy_with(args: [value.args.first, spelled(value.args.last)]) if value.kind.entry?
      return value unless value.kind.name?

      matching(value.text, value.exact).first?.try { |listed| value.copy_with(text: listed) } || value
    end

    def written(text : String) : String?
      return text.naming.kebab if matching(text.naming.kebab, false).size == 1

      "`#{text}`" if @taken.includes?(text)
    end

    def shown_listed : String
      Ctt::Wording.listed(names, "or")
    end

    def shown_refused(value : Trees::Value?) : String?
      value.try(&.as_s?)
    end
  end
end
