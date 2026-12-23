require "./tree_text"

module Ctt::Imports
  struct JsonText < TreeText
    getter text : String
    getter places : JsonPlaces

    def initialize(
      shown : String, @text : String,
      origin : Position? = nil,
      captures : Array(String) = [] of String,
    )
      super(shown, origin, captures)
      @places = JsonPlaces.new(@text)
    end

    def read : Trees::Value
      Heap.new(text.bytesize).reserve

      parsing { JsonParser.new(text).read }
    end

    def parse : JSON::Any
      parsing { JSON.parse(text) }
    end

    private def parsing(& : -> T) : T forall T
      yield
    rescue error : JSON::ParseException
      line, column = error.line_number, error.column_number
      if start = origin
        column += start.column - 1 if line == 1
        line += start.line - 1
      end

      at = Position.new(shown, line, column)
      message = error.message.to_s
      if found = Parsing::NumberRangeError::IN_JSON.match(message)
        raise Parsing::NumberRangeError.new(at, found[1])
      end

      raise Diagnostics::InvalidJsonError.new(at, message)
    end

    def holds?(content : Trees::Value, place : Trees::Place) : Bool
      place.holder.try { |holder| places.holds?(content, holder, place.steps) } || false
    end

    def place(content : Trees::Value, place : Trees::Place) : Position | String
      origin || places.at(content, place.holder, place.steps, place.on_key).try { |found| position(found) } || shown
    end

    def locator(steps : Array(JsonPlaces::Step), on_key : Bool = false) : JsonPlace
      JsonPlace.new(self, steps, on_key)
    end

    def position(steps : Array(JsonPlaces::Step), on_key : Bool) : Position
      origin || position(places.at(steps, on_key))
    end

    private def position(at : JsonPlaces::At) : Position
      Position.new(shown, at[0], at[1])
    end
  end
end
