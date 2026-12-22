module Ctt::Imports
  abstract struct TreeText
    getter shown : String
    getter origin : Position?
    getter captures : Array(String)

    def initialize(@shown : String, @origin : Position? = nil, @captures : Array(String) = [] of String)
    end

    abstract def read : Trees::Value
    abstract def holds?(content : Trees::Value, place : Trees::Place) : Bool
    abstract def place(content : Trees::Value, place : Trees::Place) : Position | String
  end
end
