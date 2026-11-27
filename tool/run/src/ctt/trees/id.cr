module Ctt::Trees
  struct Id
    def written?(written : String) : Bool
      return written == quoted unless generated?

      written.size >= GENERATED_PREFIX.size + GENERATED_SHOWN && text.starts_with?(written)
    end
  end
end
