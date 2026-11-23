module Ctt::Diagnostics
  module Collecting
    getter errors = [] of Error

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
