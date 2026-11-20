module Ctt::Diagnostics
  # Lets a check go past an error: `checking { ... }` keeps what the block
  # raises in `errors`, for the stage to report every error at once.
  module Collecting
    getter errors = [] of Error

    # Runs a step, keeping its error in `errors` so the next one still
    # runs; nil after an error.
    def self.collect(errors : Array(Error), & : -> T) : T? forall T
      yield
    rescue error : Error
      errors << error
      nil
    end

    private def checking(&) : Nil
      Collecting.collect(@errors) { yield }
    end
  end
end
