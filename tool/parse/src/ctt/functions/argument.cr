module Ctt::Functions
  abstract class Argument
    PLAIN        = PlainArgument.new
    BY_ID        = IdArgument.new
    COUNTED      = CountedArgument.new
    PLACED       = PlacedArgument.new(PLAIN)
    PLACED_BY_ID = PlacedArgument.new(BY_ID)

    abstract def parse(parser : Parsing::ValueParser, function : Function) : Syntax::Value
  end

  class PlainArgument < Argument
    def parse(parser : Parsing::ValueParser, function : Function) : Syntax::Value
      parser.parse_argument(function)
    end
  end

  class IdArgument < Argument
    def parse(parser : Parsing::ValueParser, function : Function) : Syntax::Value
      parser.parse_named(function)
    end
  end

  class CountedArgument < Argument
    def parse(parser : Parsing::ValueParser, function : Function) : Syntax::Value
      parser.refuse_count
      parser.parse_argument(function)
    end
  end

  class PlacedArgument < Argument
    def initialize(@neighbour : Argument)
    end

    def parse(parser : Parsing::ValueParser, function : Function) : Syntax::Value
      parser.parse_position { @neighbour.parse(parser, function) }
    end
  end
end
