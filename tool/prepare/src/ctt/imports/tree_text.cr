module Ctt::Imports
  abstract struct TreeText
    getter shown : String
    getter origin : Position?
    getter captures : Array(String)

    def initialize(@shown : String, @origin : Position? = nil, @captures : Array(String) = [] of String)
    end

    abstract def read : Trees::Value
  end
end
