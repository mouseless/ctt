require "./reordering"
require "./positioning"

module Ctt::Functions
  struct Move < ReorderingFunction
    include Positioning

    NAME = "move"

    ID_MARK = '#'

    def self.id_name(item : Syntax::Value) : String?
      return nil unless item.kind.name? && item.text.starts_with?(ID_MARK)

      name = item.text.lchop(ID_MARK)
      item.exact ? name[1...-1] : name
    end
  end
end
