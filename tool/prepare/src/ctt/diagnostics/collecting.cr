module Ctt::Diagnostics
  module Collecting
    def self.collect(errors : Array(Error), & : -> T) : T? forall T
      yield
    rescue error : Error
      errors << error unless errors.any? { |held| held.diagnostic == error.diagnostic }
      nil
    end

    getter errors = [] of Error

    private def checking(&) : Nil
      Collecting.collect(@errors) { yield }
    end
  end
end
