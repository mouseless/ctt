module Ctt::Imports
  abstract class SchemaReader
    getter errors = [] of Error

    def before_file? : Bool
      false
    end

    abstract def read : Syntax::SchemaBlock
  end

  class WrittenSchema < SchemaReader
    getter? before_file : Bool

    def initialize(@block : Syntax::SchemaBlock, @before_file : Bool)
    end

    def read : Syntax::SchemaBlock
      @block
    end
  end
end
