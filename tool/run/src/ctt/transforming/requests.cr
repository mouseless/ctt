module Ctt::Transforming
  class Requests
    @asked = {} of {Trees::Node, String} => Position

    def ask(node : Trees::Node, attribute_key : String, at : Position) : Nil
      @asked[{node, attribute_key}] ||= at
    end

    def withdraw(node : Trees::Node, attribute_key : String) : Nil
      @asked.delete({node, attribute_key})
    end

    def each(& : Trees::Node, String, Position ->) : Nil
      @asked.each { |(node, attribute_key), at| yield node, attribute_key, at }
    end
  end
end
