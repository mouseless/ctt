struct Ctt::Wording
  PLURALS = [
    {/$/i, "s"},
    {/s$/i, "s"},
    {/(ax|test)is$/i, "\\1es"},
    {/(octop|vir|alumn|fung|cact|foc|hippopotam|radi|stimul|syllab|nucle)us$/i, "\\1i"},
    {/(alias|bias|iris|status|campus|apparatus|virus|walrus|trellis|canvas|
      atlas|gas|bonus|census|corpus|genus|opus|lotus|plus)$/ix, "\\1es"},
    {/(buffal|tomat|volcan|ech|embarg|her|mosquit|potat|torped|vet)o$/i, "\\1oes"},
    {/([dti])um$/i, "\\1a"},
    {/sis$/i, "ses"},
    {/(?:([^f])fe|([lr])f)$/i, "\\1\\2ves"},
    {/(hive)$/i, "\\1s"},
    {/([^aeiouy]|qu)y$/i, "\\1ies"},
    {/(x|ch|ss|sh)$/i, "\\1es"},
    {/(matr|vert|ind|d)(ix|ex)$/i, "\\1ices"},
    {/(^[m|l])ouse$/i, "\\1ice"},
    {/^(ox)$/i, "\\1en"},
    {/(quiz)$/i, "\\1zes"},
    {/(buz|blit|walt)z$/i, "\\1zes"},
    {/(hoo|lea|loa|thie)f$/i, "\\1ves"},
    {/(alumn|alg|larv|vertebr)a$/i, "\\1ae"},
    {/(criteri|phenomen)on$/i, "\\1a"},
    {/(p)erson$/i, "\\1eople"},
    {/(m)an$/i, "\\1en"},
    {/(h)uman$/i, "\\1umans"},
    {/(c)hild$/i, "\\1hildren"},
    {/(s)ex$/i, "\\1exes"},
    {/(g)love$/i, "\\1loves"},
    {/(m)ove$/i, "\\1oves"},
    {/(g)oose$/i, "\\1eese"},
    {/(w)ave$/i, "\\1aves"},
    {/(f)oot$/i, "\\1eet"},
    {/(t)ooth$/i, "\\1eeth"},
    {/(c)urriculum$/i, "\\1urricula"},
    {/(d)atabase$/i, "\\1atabases"},
    {/(z)ombie$/i, "\\1ombies"},
    {/(p)ersonnel$/i, "\\1ersonnel"},
    {/(c)ache$/i, "\\1aches"},
    {/^ex$/i, "exes"},
    {/^is$/i, "are"},
    {/^was$/i, "were"},
    {/^that$/i, "those"},
    {/^this$/i, "these"},
    {/^bus$/i, "buses"},
    {/^die$/i, "dice"},
    {/^tie$/i, "ties"},
    {/(l)ens$/i, "\\1enses"},
    {/(c)love$/i, "\\1loves"},
    {/(v)alve$/i, "\\1alves"},
    {/(e)xplosive$/i, "\\1xplosives"},
    {/([sc])afe$/i, "\\1afes"},
  ]

  SINGULARS = [
    {/s$/i, ""},
    {/(n)ews$/i, "\\1ews"},
    {/([dti])a$/i, "\\1um"},
    {/(analy|ba|diagno|parenthe|progno|synop|the|ellip|empha|neuro|oa|paraly)ses$/i, "\\1sis"},
    {/([^f])ves$/i, "\\1fe"},
    {/(hive)s$/i, "\\1"},
    {/(tive)s$/i, "\\1"},
    {/([lr]|hoo|lea|loa|thie)ves$/i, "\\1f"},
    {/(^zomb)?([^aeiouy]|qu)ies$/i, "\\2y"},
    {/(s)eries$/i, "\\1eries"},
    {/(m)ovies$/i, "\\1ovie"},
    {/(x|ch|ss|sh)es$/i, "\\1"},
    {/(^[m|l])ice$/i, "\\1ouse"},
    {/(?<!^[a-z])(o)es$/i, "\\1"},
    {/(shoe)s$/i, "\\1"},
    {/(cris|ax|test)es$/i, "\\1is"},
    {/(octop|vir|alumn|fung|cact|foc|hippopotam|radi|stimul|syllab|nucle)i$/i, "\\1us"},
    {/(alias|bias|iris|status|campus|apparatus|virus|walrus|trellis|canvas|
      atlas|gas|bonus|census|corpus|genus|opus|lotus|plus|octopus)es$/ix, "\\1"},
    {/^(ox)en/i, "\\1"},
    {/(matr|d)ices$/i, "\\1ix"},
    {/(vert|ind)ices$/i, "\\1ex"},
    {/(quiz)zes$/i, "\\1"},
    {/(buz|blit|walt)zes$/i, "\\1z"},
    {/(alumn|alg|larv|vertebr)ae$/i, "\\1a"},
    {/(criteri|phenomen)a$/i, "\\1on"},
    {/([b|r|c]ook|room|smooth)ies$/i, "\\1ie"},
    {/(p)eople$/i, "\\1erson"},
    {/(m)en$/i, "\\1an"},
    {/(h)umans$/i, "\\1uman"},
    {/(c)hildren$/i, "\\1hild"},
    {/(s)exes$/i, "\\1ex"},
    {/(g)loves$/i, "\\1love"},
    {/(m)oves$/i, "\\1ove"},
    {/(g)eese$/i, "\\1oose"},
    {/(w)aves$/i, "\\1ave"},
    {/(f)eet$/i, "\\1oot"},
    {/(t)eeth$/i, "\\1ooth"},
    {/(c)urricula$/i, "\\1urriculum"},
    {/(d)atabases$/i, "\\1atabase"},
    {/(z)ombies$/i, "\\1ombie"},
    {/(p)ersonnel$/i, "\\1ersonnel"},
    {/(c)aches$/i, "\\1ache"},
    {/^exes$/i, "ex"},
    {/^are$/i, "is"},
    {/^were$/i, "was"},
    {/^those$/i, "that"},
    {/^these$/i, "this"},
    {/^buses$/i, "bus"},
    {/^dice$/i, "die"},
    {/^ties$/i, "tie"},
    {/(l)enses$/i, "\\1ens"},
    {/(c)loves$/i, "\\1love"},
    {/(v)alves$/i, "\\1alve"},
    {/(e)xplosives$/i, "\\1xplosive"},
    {/([tfwrl])axes$/i, "\\1ax"},
    {/(bonus|census|corpus|genus|opus|lotus|plus|redis)$/i, "\\1"},
    {/((?:dri|cur|ner|ser|groo|sto|sla|ca|gra|sha|slee|oli|sol|di|sa)ve)s$/i, "\\1"},
    {/(base)s$/i, "\\1"},
  ]

  UNCOUNTABLES = Set{
    "staff", "training", "equipment", "information", "corn", "milk", "rice", "money", "species", "series", "fish",
    "sheep", "deer", "aircraft", "oz", "tsp", "tbsp", "ml", "l", "water", "waters", "semen", "sperm", "bison", "grass",
    "hair", "mud", "elk", "luggage", "moose", "offspring", "salmon", "shrimp", "someone", "swine", "trout", "tuna",
    "corps", "scissors", "means", "mail", "pliers", "sheers", "clothes", "apparatus", "chassis", "debris", "metadata",
    "software", "hardware", "middleware", "firmware", "feedback", "research", "info", "audio", "traffic", "knowledge",
    "advice", "evidence",
  }

  LETTER_S = /\A[sS]+\z/

  private def ruled_plural(word : String) : String
    return "#{word[0]}s" if word.matches?(LETTER_S)

    result = applied(PLURALS, word)
    as_singular = applied(SINGULARS, word)
    as_singular_as_plural = as_singular.try { |singular| applied(PLURALS, singular) }
    plural = as_singular && as_singular != word && "#{as_singular}s" != word && as_singular_as_plural == word
    return word if plural && result != word

    result || word
  end

  private def ruled_singular(word : String) : String
    return word[0].to_s if word.matches?(LETTER_S)

    result = applied(SINGULARS, word)
    as_plural = applied(PLURALS, word)
    return result || word if as_plural == word || "#{word}s" == as_plural

    as_plural_as_singular = as_plural.try { |plural| applied(SINGULARS, plural) }
    return result || word if as_plural_as_singular != word || result == word

    word
  end

  private def applied(rules : Array(Tuple(Regex, String)), word : String) : String?
    return word if word.empty? || UNCOUNTABLES.includes?(word)

    rules.reverse_each do |pattern, replacement|
      next unless word.matches?(pattern)

      return word.gsub(pattern, replacement)
    end
  end
end
