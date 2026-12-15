//// Inflect writes small pieces of English text for people: counts with
//// the right plural, lists joined with "and", numbers with thousands
//// separators, aligned columns and simple templates.
////
//// ```gleam
//// import inflect
////
//// inflect.count(1, "chapter")        // "1 chapter"
//// inflect.count(3, "chapter")        // "3 chapters"
//// inflect.count(1200, "story")       // "1,200 stories"
//// inflect.and_list(["Ana", "Luis", "Mei"])  // "Ana, Luis and Mei"
//// inflect.fill("Hello, {name}!", [#("name", "Ana")])  // Ok("Hello, Ana!")
//// ```
////
//// English only for now. Words with irregular plurals that are not in the
//// small built-in list can be given by hand with `count_as`.

import gleam/int
import gleam/list
import gleam/string
import gleam/string_tree

/// A count and a noun, with the noun made plural when the count is not 1.
/// The count gets thousands separators.
pub fn count(amount: Int, noun: String) -> String {
  count_as(amount, noun, plural(noun))
}

/// A count with both forms of the noun given, for words the rules get wrong.
///
/// ```gleam
/// inflect.count_as(2, "cactus", "cacti")  // "2 cacti"
/// ```
pub fn count_as(amount: Int, singular: String, plural: String) -> String {
  number(amount) <> " " <> pick(amount, singular, plural)
}

/// The singular when the amount is 1 or -1, the plural otherwise.
pub fn pick(amount: Int, singular: String, plural: String) -> String {
  case amount {
    1 | -1 -> singular
    _ -> plural
  }
}

/// The English plural of a noun, by the common rules: `box` to `boxes`,
/// `story` to `stories`, `day` to `days`, `leaf` to `leaves`, plus a few
/// irregular words such as `person` to `people`. A capital first letter
/// is kept.
pub fn plural(noun: String) -> String {
  let lower = string.lowercase(noun)
  case list.key_find(irregular, lower) {
    Ok(form) -> match_case(noun, form)
    Error(Nil) -> regular_plural(noun, lower)
  }
}

const irregular = [
  #("person", "people"),
  #("child", "children"),
  #("man", "men"),
  #("woman", "women"),
  #("mouse", "mice"),
  #("tooth", "teeth"),
  #("foot", "feet"),
  #("goose", "geese"),
  #("ox", "oxen"),
  #("sheep", "sheep"),
  #("fish", "fish"),
  #("series", "series"),
  #("species", "species"),
  #("information", "information"),
  #("index", "indexes"),
  #("criterion", "criteria"),
  #("phenomenon", "phenomena"),
  #("datum", "data"),
  #("life", "lives"),
  #("wife", "wives"),
  #("knife", "knives"),
  #("leaf", "leaves"),
  #("half", "halves"),
  #("self", "selves"),
  #("shelf", "shelves"),
  #("wolf", "wolves"),
  #("thief", "thieves"),
  #("hero", "heroes"),
  #("potato", "potatoes"),
  #("tomato", "tomatoes"),
  #("echo", "echoes"),
  #("quiz", "quizzes"),
]

fn regular_plural(noun: String, lower: String) -> String {
  let ends = fn(suffix) { string.ends_with(lower, suffix) }
  case
    ends("s") || ends("x") || ends("z") || ends("ch") || ends("sh"),
    ends("y") && !vowel_before_last(lower)
  {
    True, _ -> noun <> "es"
    _, True -> string.drop_end(noun, 1) <> "ies"
    _, _ -> noun <> "s"
  }
}

fn vowel_before_last(word: String) -> Bool {
  case string.length(word) >= 2 {
    False -> False
    True ->
      case string.slice(word, string.length(word) - 2, 1) {
        "a" | "e" | "i" | "o" | "u" -> True
        _ -> False
      }
  }
}

fn match_case(original: String, form: String) -> String {
  case string.pop_grapheme(original) {
    Ok(#(first, _)) ->
      case first != string.lowercase(first) {
        True -> capitalise(form)
        False -> form
      }
    Error(Nil) -> form
  }
}

/// The first letter in capitals, the rest as it is.
pub fn capitalise(text: String) -> String {
  case string.pop_grapheme(text) {
    Ok(#(first, rest)) -> string.uppercase(first) <> rest
    Error(Nil) -> text
  }
}

/// A whole number with commas between thousands: `1200` to `"1,200"`.
pub fn number(amount: Int) -> String {
  number_with(amount, ",")
}

/// A whole number with your own thousands separator, such as `"."` or a
/// space.
pub fn number_with(amount: Int, separator: String) -> String {
  let digits = int.to_string(int.absolute_value(amount))
  let sign = case amount < 0 {
    True -> "-"
    False -> ""
  }
  sign <> group(string.to_graphemes(digits), separator)
}

fn group(digits: List(String), separator: String) -> String {
  digits
  |> list.reverse
  |> list.sized_chunk(3)
  |> list.map(fn(chunk) { chunk |> list.reverse |> string.concat })
  |> list.reverse
  |> string.join(separator)
}

/// `1st`, `2nd`, `3rd`, `4th`, `11th`, `21st`, `112th`.
pub fn ordinal(amount: Int) -> String {
  let last_two = int.absolute_value(amount) % 100
  let suffix = case last_two >= 11 && last_two <= 13, last_two % 10 {
    True, _ -> "th"
    False, 1 -> "st"
    False, 2 -> "nd"
    False, 3 -> "rd"
    False, _ -> "th"
  }
  int.to_string(amount) <> suffix
}

/// Items joined with commas and "and": `"Ana"`, `"Ana and Luis"`,
/// `"Ana, Luis and Mei"`.
pub fn and_list(items: List(String)) -> String {
  join_last(items, " and ")
}

/// Items joined with commas and "or".
pub fn or_list(items: List(String)) -> String {
  join_last(items, " or ")
}

/// Items joined with commas and your own last joiner, such as `" & "`.
pub fn join_last(items: List(String), last: String) -> String {
  case list.reverse(items) {
    [] -> ""
    [only] -> only
    [final, ..rest] -> string.join(list.reverse(rest), ", ") <> last <> final
  }
}

/// Text cut to at most `limit` characters, ending in `…` when it was cut.
pub fn truncate(text: String, limit: Int) -> String {
  case string.length(text) <= limit {
    True -> text
    False ->
      case limit <= 1 {
        True -> string.slice(text, 0, limit)
        False -> string.trim_end(string.slice(text, 0, limit - 1)) <> "…"
      }
  }
}

pub type Align {
  Left
  Right
}

/// Rows of cells set out in columns, two spaces apart, every cell aligned
/// left. Rows may have different lengths. No line has trailing spaces.
///
/// ```gleam
/// inflect.columns([["Chapter", "Words"], ["Sea", "1,200"]])
/// // "Chapter  Words\nSea      1,200"
/// ```
pub fn columns(rows: List(List(String))) -> String {
  columns_aligned(rows, [])
}

/// Like `columns`, with an alignment for each column. Columns past the end
/// of `aligns` are aligned left.
///
/// ```gleam
/// inflect.columns_aligned(rows, [inflect.Left, inflect.Right])
/// ```
pub fn columns_aligned(
  rows: List(List(String)),
  aligns: List(Align),
) -> String {
  let widths = column_widths(rows)
  rows
  |> list.map(fn(row) { line(row, widths, aligns) })
  |> string.join("\n")
}

fn column_widths(rows: List(List(String))) -> List(Int) {
  list.fold(rows, [], fn(widths, row) {
    let lengths = list.map(row, string.length)
    merge_widths(widths, lengths)
  })
}

fn merge_widths(a: List(Int), b: List(Int)) -> List(Int) {
  case a, b {
    [x, ..xs], [y, ..ys] -> [int.max(x, y), ..merge_widths(xs, ys)]
    [], rest | rest, [] -> rest
  }
}

fn line(row: List(String), widths: List(Int), aligns: List(Align)) -> String {
  pad_cells(row, widths, aligns, [])
  |> string.join("  ")
  |> string.trim_end
}

fn pad_cells(
  cells: List(String),
  widths: List(Int),
  aligns: List(Align),
  out: List(String),
) -> List(String) {
  case cells {
    [] -> list.reverse(out)
    [cell, ..rest] -> {
      let #(width, widths) = case widths {
        [w, ..ws] -> #(w, ws)
        [] -> #(0, [])
      }
      let #(align, aligns) = case aligns {
        [a, ..others] -> #(a, others)
        [] -> #(Left, [])
      }
      let padded = case align {
        Left -> string.pad_end(cell, width, " ")
        Right -> string.pad_start(cell, width, " ")
      }
      pad_cells(rest, widths, aligns, [padded, ..out])
    }
  }
}

pub type FillError {
  /// The template names a value that was not given.
  UnknownName(String)
  /// A `{` with no `}` after it.
  Unclosed
}

/// Fills `{name}` places in a template. `{{` and `}}` write a brace.
///
/// ```gleam
/// inflect.fill("{count} left in {book}", [#("count", "3"), #("book", "Sea")])
/// // Ok("3 left in Sea")
/// ```
pub fn fill(
  template: String,
  with values: List(#(String, String)),
) -> Result(String, FillError) {
  fill_loop(template, values, string_tree.new())
}

fn fill_loop(
  rest: String,
  values: List(#(String, String)),
  out: string_tree.StringTree,
) -> Result(String, FillError) {
  case rest {
    "" -> Ok(string_tree.to_string(out))
    "{{" <> rest -> fill_loop(rest, values, string_tree.append(out, "{"))
    "}}" <> rest -> fill_loop(rest, values, string_tree.append(out, "}"))
    "{" <> rest ->
      case string.split_once(rest, "}") {
        Error(Nil) -> Error(Unclosed)
        Ok(#(name, after)) ->
          case list.key_find(values, string.trim(name)) {
            Ok(value) ->
              fill_loop(after, values, string_tree.append(out, value))
            Error(Nil) -> Error(UnknownName(string.trim(name)))
          }
      }
    _ -> {
      let assert Ok(#(char, rest)) = string.pop_grapheme(rest)
      fill_loop(rest, values, string_tree.append(out, char))
    }
  }
}
