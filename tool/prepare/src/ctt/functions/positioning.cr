module Ctt::Functions
  module Positioning
    def check_position(position : Declarations::Value, checking : Checking) : Nil
      return if position.kind.name? && WORDS.includes?(position.text)
      return position.args.each { |neighbour| Functions.check_item(neighbour, checking) } if position.kind.call?

      Functions.check(position, checking)
    end
  end
end
