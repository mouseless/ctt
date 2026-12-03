require "./simple_selector"
require "./attribute_reader"

module Ctt::Selectors
  struct AttributeNodeSelector < SimpleSelector
    include AttributeReader

    enum Form
      Bracket
      Call
    end

    getter simple_selectors : Array(SimpleSelector)
    getter form : Form

    def initialize(
      name : String, position : Position, @simple_selectors : Array(SimpleSelector),
      @form : Form = Form::Bracket,
    )
      super(name, position)
    end

    def computed? : Bool
      simple_selectors.any?(&.computed?)
    end

    def to_s(io : IO) : Nil
      if form.call?
        io << '.' << name << '('
        simple_selectors.each(&.to_s(io))
        io << ')'
      else
        io << '[' << name
        simple_selectors.each(&.to_s(io))
        io << ']'
      end
    end
  end
end
