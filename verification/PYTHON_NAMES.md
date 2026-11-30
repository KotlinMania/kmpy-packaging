# Python names in emitted Kotlin

The translator follows rust-kotlin's underscore normalization and post-emission
lexical check. Ordinary variables and functions use camel case for underscore
segments. Type names use Pascal case for underscore segments. A strict
`SCREAMING_SNAKE_CASE` module binding may keep its spelling. A Python binding
named `_` becomes `unused`; it is not confused with a Kotlin wildcard.

| Python | Kotlin |
|---|---|
| `read_value` | `readValue` |
| `_key` | `key` |
| `__version__` | `version` |
| `VERSION_PATTERN` | `VERSION_PATTERN` |
| `__lt__` | `lt` |
| `when` | `whenBranch` |

These are spellings, not protocol semantics: the emitter handles proven
Kotlin overrides separately, and does not replace Python ordering with
`Comparable`. Original Python spellings stay in scope lookup and generated
provenance comments; Python input, literal strings and C symbol names are not
rewritten. If two spellings converge in the same emitted scope, translation
fails before generating a file, in either declaration order.
