module Ctt::Trees
  struct Entry
    property attachment : Attachment? = nil

    def attached_as(owner : Node, attribute_key : String, at : Int32) : Attachment
      Attachment.new(owner, attribute_key, value, key: key, index: (at unless key))
    end
  end
end
