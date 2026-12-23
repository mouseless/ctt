module Ctt::Functions
  struct Without
    def evaluate(call : Declarations::Value, context : Context) : Result
      result, *left = call.args.map do |argument|
        given = argument.evaluate(context)
        given.error ? return given : given
      end
      taken = left.flat_map(&.listed.map(&.given)).to_set

      result.with_items(result.listed.reject { |item| taken.includes?(item.given) })
    end
  end
end
