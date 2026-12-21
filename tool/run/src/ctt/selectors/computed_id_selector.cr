module Ctt::Selectors
  struct ComputedIdSelector
    TEXT_FUNCTIONS = {
      Functions::Kebab::NAME, Functions::Snake::NAME, Functions::Camel::NAME, Functions::Pascal::NAME,
      Functions::Constant::NAME, Functions::Title::NAME, Functions::Sentence::NAME, Functions::Upper::NAME,
      Functions::Lower::NAME, Functions::Plural::NAME, Functions::Singular::NAME, Functions::Concat::NAME,
    }

    class Resolved
      property selector : SimpleSelector? = nil
    end

    @context : Functions::Applying? = nil
    @evaluated : Box(Declarations::Value)? = nil
    @resolved : Resolved? = nil

    protected setter context : Functions::Applying?
    protected setter evaluated : Box(Declarations::Value)?
    protected setter resolved : Resolved?

    def self.fixed?(value : Syntax::Value) : Bool
      return true if value.kind.text? || value.kind.number? || value.kind.boolean?
      return false unless value.kind.call?
      return true if value.text == Functions::Current::NAME
      return false if value.args.empty? || !TEXT_FUNCTIONS.includes?(value.text)

      (value.args + value.from).all? { |arg| fixed?(arg) }
    end

    def fixed? : Bool
      !@resolved.nil?
    end

    def bound(context : Functions::Context) : SimpleSelector
      copy = dup
      copy.context = Functions::Applying.new(context)
      copy.evaluated = Box.new(Declarations::Value.of(value))
      copy.resolved = Resolved.new if ComputedIdSelector.fixed?(value)

      copy
    end

    def at(node : Trees::Node) : SimpleSelector
      applying = @context || return self
      resolved = @resolved || return resolve(applying, node)

      resolved.selector ||= resolve(applying, node)
    end

    private def resolve(applying : Functions::Applying, node : Trees::Node) : SimpleSelector
      evaluated = @evaluated.try(&.object) || Declarations::Value.of(value)
      name = evaluated.evaluate(applying.testing(node)).value.try(&.as_s?) || return self

      IdSelector.new(name, position, exact: true)
    end

    def settled_on(item : Trees::Value) : SimpleSelector?
      name = item.as_s? || return nil

      IdSelector.new(name, position, exact: true) if item?(value)
    end

    def matches?(node : Trees::Node) : Bool
      false
    end

    def failure(node : Trees::Node) : Miss
      Miss.new.text(expected_opening).value(to_s).text(" but it gives no ID")
    end
  end
end
