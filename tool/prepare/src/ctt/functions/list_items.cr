module Ctt::Functions
  module ListItems
    private def item_checking(call : Declarations::Value, checking : Checking) : Checking
      declaration = checking.listing.try(&.declaration) || return checking
      types = call.args.first.given(checking).try(&.values) || return checking

      checking.copy_with(listing: Listing.new(types, declaration.property, declaration))
    end
  end
end
