module Ctt::Functions
  struct Remove
    def apply(held : Array(JSON::Any)?, values : Array(JSON::Any)) : JSON::Any?
      held.try { |list| JSON::Any.new(list - values) }
    end

    def action : Transforming::Action
      Transforming::Action::Remove
    end
  end
end
