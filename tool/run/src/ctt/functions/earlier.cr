module Ctt::Functions
  class Earlier
    @values = {} of {Trees::Node, String} => Trees::Value?

    def keep(node : Trees::Node, attribute_key : String, & : -> Trees::Value?) : Nil
      @values.put_if_absent({node, attribute_key}) { yield }
    end

    def value(node : Trees::Node, attribute_key : String, & : -> Trees::Value?) : Trees::Value?
      @values.fetch({node, attribute_key}) { yield }
    end

    def clear : Nil
      @values.clear
    end
  end
end
