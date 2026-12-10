module Ctt::Declarations::Values
  struct Json
    def evaluate(context : Functions::Context) : Functions::Result
      call = args.first? || return super
      result = call.evaluate(context)
      return result if result.error

      Functions::Result.new(result.value.try { |given| Trees::Value.json(given) unless given.none? } || Trees::NONE)
    end
  end
end
