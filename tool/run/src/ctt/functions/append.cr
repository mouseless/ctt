module Ctt::Functions
  struct Append
    def apply(held : Array(Trees::Value)?, values : Array(Trees::Value)) : Array(Trees::Value)?
      (held || [] of Trees::Value) + values
    end

    def action : Transforming::Action
      Transforming::Action::Add
    end
  end
end
