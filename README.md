# Inflect

Small pieces of English text for people, written in Gleam.

```gleam
import inflect

inflect.count(1, "chapter")               // "1 chapter"
inflect.count(1200, "story")              // "1,200 stories"
inflect.count(2, "person")                // "2 people"
inflect.count_as(2, "cactus", "cacti")    // "2 cacti"
inflect.number(1234567)                   // "1,234,567"
inflect.ordinal(22)                       // "22nd"
inflect.and_list(["Ana", "Luis", "Mei"])  // "Ana, Luis and Mei"
inflect.truncate("Sea and Sky", 8)        // "Sea and…"
inflect.fill("{count} left in {book}", [#("count", "3"), #("book", "Sea")])
// Ok("3 left in Sea")

inflect.columns_aligned(
  [["Chapter", "Words"], ["Sea", "1,200"], ["Sky", "80"]],
  [inflect.Left, inflect.Right],
)
// Chapter  Words
// Sea      1,200
// Sky         80
```

English only for now. The plural rules cover the common endings and a short
list of irregular words; `count_as` takes both forms for any other word.

Depends only on `gleam_stdlib`, tested on Erlang and JavaScript:

```sh
gleam test --target erlang
gleam test --target javascript
```

The toolchain versions are in `.tool-versions` (asdf).

## License

MIT License - Copyright (c) 2026 Antonio Ognio

Made with ❤ from 🇵🇪. El Perú es clave 🔑.
