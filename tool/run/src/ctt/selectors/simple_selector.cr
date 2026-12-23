module Ctt::Selectors
  abstract class SimpleSelector
    abstract def matches?(node : Trees::Node) : Bool

    def bound(context : Functions::Context) : SimpleSelector
      self
    end

    def at(node : Trees::Node) : SimpleSelector
      self
    end

    def settled_on(item : Trees::Value) : SimpleSelector?
      self unless computed?
    end

    private def item?(value : Syntax::Value?) : Bool
      return false unless value

      value.kind.call? && value.text == Functions::Item::NAME && value.args.empty? && value.from.empty?
    end

    def match_node(node : Trees::Node) : Trees::Node?
      node.match_node
    end

    def key?(key : String) : Bool
      false
    end

    def key_at?(key : String, node : Trees::Node?, place : {Int32, Int32}? = nil) : Bool
      (node ? at(node) : self).key?(key)
    end

    def sourceless_match? : Bool
      false
    end

    def failure(node : Trees::Node) : Miss
      raise "BUG: #{self} never misses a source node"
    end

    def key_failure(key : String) : Miss
      Miss.new.text(expected_opening).value(to_s).text(" but its entry is ").value(entry(key))
    end

    private def entry(key : String) : String
      IdSelector.text(key, false)
    end

    def sourceless : Miss
      Miss.new.text(expected_opening).value(to_s).text(" but it has no source")
    end

    private def expected_opening : String
      "expected "
    end
  end
end
