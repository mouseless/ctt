module Ctt::Functions
  struct AsEnum
    def converted(item : Trees::Value) : Trees::Value?
      item if item.as_s?
    end

    def converted(item : Trees::Value, context : Context) : Trees::Value?
      listing = context.listing || return converted(item)

      AsEnum.named(item, listing).try { |names| Trees::Value.new(names.first) if names.size == 1 }
    end

    def read_as(context : Context) : String?
      context.listing.try { |listing| "a text naming #{listing.shown_listed}" }
    end

    private def failed(
      call : Declarations::Value,
      given : Declarations::Value,
      item : Trees::Value,
      context : Context,
    ) : Result
      listing = context.listing
      text = item.as_s?
      return super unless listing && text

      at = given.position
      names = AsEnum.named(item, listing) || [] of String
      return Result.new(error: AmbiguousTextError.new(at, text, context.listed.not_nil!, names)) if names.size > 1

      wanted = read_as(context).not_nil!
      Result.new(error: UnreadTextError.new(at, "#{call.text}()", wanted, text, text.naming.hint(listing.names)))
    end

    def self.named(item : Trees::Value, listing : Attributes::EnumType) : Array(String)?
      text = item.as_s? || return nil
      exact = listing.matching(text, true)

      exact.empty? ? listing.matching(text.naming.kebab, false) : exact
    end
  end
end
