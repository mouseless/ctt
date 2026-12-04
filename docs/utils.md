# Utils

The utilities, a section each: what each is and does. Its details are its unit
specs.

## Wording

Wording converts a text, word by word. It knows nothing of the language.

### `camel`

`camel` joins the words, each capitalized but the first, which is lowercase. A
capital run keeps its capitals, but as the first word.

### `constant`

`constant` writes the words in uppercase, joined by `_`.

### `kebab`

`kebab` writes the words in lowercase, joined by `-`.

### `lower`

`lower` makes every letter lowercase. It splits nothing, as CSS's
`text-transform` does.

### `pascal`

`pascal` joins the words, each capitalized. A capital run keeps its capitals.

### `plural`

`plural` makes a text's last word plural, by English rules. The rest of the
text stays as written: `OrderLine` gives `OrderLines`.

- The words are the ones [`words()`](../lang/functions/words.md) gives.
- An irregular word counts only as the whole last word.
- An uncountable last word stays as it is.
- A last word already plural stays as it is.

### `sentence`

`sentence` writes the first word capitalized and the rest in lowercase, joined
by spaces. A capital run keeps its capitals.

### `singular`

`singular` makes a text's last word singular, as `plural` does the opposite:
`OrderLines` gives `OrderLine`.

Its rules are `plural`'s, and a last word already singular stays as it is.

### `snake`

`snake` writes the words in lowercase, joined by `_`.

### `title`

`title` writes the words capitalized, joined by spaces. A capital run keeps its
capitals.

- Small words stay lowercase unless first: short articles, conjunctions and
  prepositions. Only `title` has them.

### `upper`

`upper` makes every letter uppercase. It splits nothing, as CSS's
`text-transform` does.

### `words`

`words` splits a text into its words, where
[`words()`](../lang/functions/words.md) says they are. It's the one split every
case here uses, but `upper` and `lower`.

- A capital run is one word.
- A digit stays with the word before it.
- A kebab, snake or camel text holds no acronym, so a case made from it has
  none.
