require "./reordering"
require "./positioning"

module Ctt::Functions
  struct Move < ReorderingFunction
    include Positioning

    NAME    = "move"
    ID_MARK = '#'

    POSITION = 1

    def argument(at : Int32) : Argument
      at == POSITION ? Argument::PLACED_BY_ID : Argument::BY_ID
    end

    def self.id_name(item : Syntax::Value) : String?
      return nil unless item.kind.name? && item.text.starts_with?(ID_MARK)

      name = item.text.lchop(ID_MARK)
      item.exact ? name[1...-1] : name
    end
  end
end
