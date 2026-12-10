module Ctt::Functions
  struct Append
    def edit(items : Trees::Items?, values : Array(Trees::Value), call : Declarations::Value) : Trees::Items?
      held = items || Trees::Items.new
      values.each { |value| held << Trees::Entry.new(value) }
      held
    end

    def action : Transforming::Action
      Transforming::Action::Add
    end
  end
end
