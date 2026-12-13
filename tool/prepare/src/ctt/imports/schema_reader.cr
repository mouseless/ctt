module Ctt::Imports
  abstract class SchemaReader
    getter errors = [] of Error

    abstract def read : Syntax::SchemaBlock
  end

  class WrittenSchema < SchemaReader
    def initialize(@block : Syntax::SchemaBlock)
    end

    def read : Syntax::SchemaBlock
      @block
    end
  end
end
