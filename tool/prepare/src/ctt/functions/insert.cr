module Ctt::Functions
  struct Insert
    private def check_place(call : Declarations::Value, checking : Checking) : Nil
      check_position(call.args[POSITION], checking)
    end

    def arguments : Range(Int32, Int32)
      2..MANY
    end
  end
end
