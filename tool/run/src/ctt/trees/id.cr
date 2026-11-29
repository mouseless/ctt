module Ctt::Trees
  struct Id
    def written?(written : String) : Bool
      plain = Id.unquoted(written) || return false
      return plain == text if !generated? || Id.quoted?(written)

      plain.size >= GENERATED_PREFIX.size + GENERATED_SHOWN && text.starts_with?(plain)
    end
  end
end
