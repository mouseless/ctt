module Ctt::Imports
  class JsonPlace
    include Locator

    def initialize(@text : JsonText, @steps : Array(JsonPlaces::Step), @on_key : Bool)
    end

    def position : Position
      @text.position(@steps, @on_key)
    end

    def within(steps : Array(Int32)) : Locator
      JsonPlace.new(@text, @steps + steps.map(&.as(JsonPlaces::Step)), @on_key && steps.empty?)
    end
  end
end
