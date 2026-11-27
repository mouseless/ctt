module Ctt::Functions
  class Earlier
    @values = {} of {Trees::Node, String} => JSON::Any?

    def keep(node : Trees::Node, attribute_key : String, & : -> JSON::Any?) : Nil
      @values.put_if_absent({node, attribute_key}) { yield }
    end

    def value(node : Trees::Node, attribute_key : String, & : -> JSON::Any?) : JSON::Any?
      @values.fetch({node, attribute_key}) { yield }
    end

    def clear : Nil
      @values.clear
    end
  end
end
