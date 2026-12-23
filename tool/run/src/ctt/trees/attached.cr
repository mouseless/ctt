module Ctt::Trees
  module Attached
    @attachment : Box(Attachment)? = nil

    def attachment : Attachment?
      @attachment.try(&.object)
    end

    def attachment=(attachment : Attachment?) : Attachment?
      @attachment = attachment.try { |held| Box.new(held) }

      attachment
    end
  end
end
