# Utils

The utilities, a section each, say what each one is and does. Its details are
its unit specs.

## Wording

Wording converts a text, word by word. It knows nothing of the language.

### `article`

`article` puts `a` or `an` before a text, by how its first word sounds.

- `an` before a vowel, and `a` before anything else: `a string`,
  `an integer`.
- `a` where a vowel sounds as y or w: `a user`, `a unit`, but
  `an uninstalled`. That's a first word that starts with `uni` (but not `unin`
  or `unim`), `use`, `usu`, `uti`, `uri`, `url`, `eu`, `one` or `once`.
- `an` where the h is silent: `an hour`. That's a first word that starts with
  `hour`, `honest`, `hono` or `heir`.
- An all-caps first word is read letter by letter: `an XML`, `an SQL`,
  `a URL`, `a CSV`. `an` goes before a letter whose name starts with a vowel:
  `a`, `e`, `f`, `h`, `i`, `l`, `m`, `n`, `o`, `r`, `s` and `x`.

### `camel`

`camel` joins the words. Each is capitalized but the first, which is lowercase.
A capital run keeps its capitals, except as the first word.

### `constant`

`constant` writes the words in uppercase, joined by `_`.

### `counted`

`counted` puts a count before a noun, as `inflected` gives the noun:
`0 lines`, `1 line`, `3 lines`.

### `inflected`

`inflected` gives a noun as it reads after a count. For one, it's as it is. For
any other count, it's `plural`.

### `kebab`

`kebab` writes the words in lowercase, joined by `-`.

### `listed`

`listed` joins texts with commas, and `and` before the last: `a, b and c`.
Another conjunction can take `and`'s place: `a, b or c`. One text stands alone,
and none gives `""`.

### `lower`

`lower` makes every letter lowercase. It splits nothing, as CSS's
`text-transform` does.

### `pascal`

`pascal` capitalizes the words and joins them. A capital run keeps its
capitals.

### `plural`

`plural` makes a text's last word plural, by English rules. The rest of the
text stays as written: `OrderLine` gives `OrderLines`.

- The words are the ones [`words()`](../lang/functions/words.md) gives.
- An irregular word counts as the end of the last word, as in Humanizer:
  `SalesWoman` gives `SalesWomen`.
- A word ending in `man` that isn't a man takes an `s`, as Humanizer has
  `human`: `german`, `roman`, `shaman`, `talisman`, `ottoman`, `caiman` and
  `cayman`.
- An uncountable last word stays as it is.
- A last word already plural stays as it is.
- The last word keeps its case, all caps included: `ORDER_LINE` gives
  `ORDER_LINES`.

### `replace`

`replace` makes a text's first match the replacement. A text with no match
stays as it is.

### `replace_all`

`replace_all` makes every match the replacement. A text with no match stays as
it is.

### `sentence`

`sentence` writes the first word capitalized and the rest in lowercase, joined
by spaces. A capital run keeps its capitals.

### `singular`

`singular` makes a text's last word singular: `OrderLines` gives `OrderLine`.
`plural` does the opposite.

Its rules are `plural`'s. A last word already singular stays as it is.

### `snake`

`snake` writes the words in lowercase, joined by `_`.

### `split`

`split` gives a text's parts between each separator. When the separator never
comes, it gives the whole text.

### `title`

`title` capitalizes the words and joins them by spaces. A capital run keeps its
capitals.

- Small words stay lowercase unless first: short articles, conjunctions and
  prepositions. Only `title` has them.

### `upper`

`upper` makes every letter uppercase. It splits nothing, as CSS's
`text-transform` does.

### `without_words`

`without_words` takes some words out of a text, and keeps the rest as written:
`GetSettings` less `Get` gives `Settings`.

- Only whole words go: `GetSettings` less `Set` stays as it is.
- The separators after a word go with it, or those before it when it's last:
  `get-settings-list` less `settings` gives `get-list`.
- Every word gone gives `""`.

### `words`

`words` splits a text into its words, where
[`words()`](../lang/functions/words.md) says they are. Every case here uses this
one split, except `upper` and `lower`.

- A capital run is one word.
- A digit stays with the word before it.
- A kebab, snake or camel text holds no acronym, so a case made from it has
  none.
- A text with no lowercase letter, such as `ORDER_LINE`, holds no acronym
  either. Its case never changes, so `pascal` makes it `OrderLine`.
