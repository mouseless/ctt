module Ctt::Functions
  module ListItems
    def check(call : Declarations::Value, checking : Checking) : Nil
      check_list(call, checking)
      call.args.skip(1).each { |argument| Functions.check(argument, checking) }
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      call.args.first.given(checking)
    end

    private def check_list(call : Declarations::Value, checking : Checking) : Nil
      list = call.args.first
      Functions.check(list, checking)
      given = list.given(checking) || return

      raise ListExpectedError.new(list.position, call.text, given.shown) if given.json?
    end

    private def item_checking(call : Declarations::Value, checking : Checking) : Checking
      declaration = checking.listing.try(&.declaration) || return checking
      types = call.args.first.given(checking).try(&.values) || return checking

      checking.copy_with(listing: Listing.new(types, declaration.property, declaration))
    end
  end
end
