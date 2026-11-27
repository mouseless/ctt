module Ctt::Functions
  struct Append
    def apply(held : Array(JSON::Any)?, values : Array(JSON::Any)) : JSON::Any?
      JSON::Any.new((held || [] of JSON::Any) + values)
    end

    def action : Transforming::Action
      Transforming::Action::Add
    end
  end
end
