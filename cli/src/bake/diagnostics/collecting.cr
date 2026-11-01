module Bake::Diagnostics
  # Lets a check go past an error: `checking { ... }` keeps what the block
  # raises in `errors`, for the stage to report every error at once.
  module Collecting
    getter errors = [] of Error

    private def checking(&) : Nil
      yield
    rescue error : Error
      @errors << error
    end
  end
end
