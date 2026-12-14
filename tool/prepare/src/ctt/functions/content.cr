module Ctt::Functions
  struct Content
    def check(call : Declarations::Value, checking : Checking) : Nil
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      checking.content.try { |outer| return outer }
      node_type = checking.node_type
      checking.attached.try { |attached| return attached } if checking.read_tree && node_type.nil?
      if checking.read_tree && checking.place.nil?
        return node_type.try { |known| Given.nodes(known.keyword) } || Given.either
      end

      place = checking.place || return Given.nodes(node_type.try(&.keyword) || Given::NODE)
      attribute = node_type.try(&.attribute_named(place.attribute)) || return nil
      return Given.read(attribute, checking.schema) unless place.entries && attribute.holds_values?

      Given.values(attribute.data_types, GivenShape::Entry)
    end

    def arguments : Range(Int32, Int32)
      0..0
    end
  end
end
