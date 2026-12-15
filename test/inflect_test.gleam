import gleeunit
import inflect

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn count_test() {
  assert inflect.count(0, "chapter") == "0 chapters"
  assert inflect.count(1, "chapter") == "1 chapter"
  assert inflect.count(2, "chapter") == "2 chapters"
  assert inflect.count(-1, "point") == "-1 point"
  assert inflect.count(1200, "story") == "1,200 stories"
  assert inflect.count(2, "person") == "2 people"
  assert inflect.count_as(2, "cactus", "cacti") == "2 cacti"
}

pub fn plural_rules_test() {
  assert inflect.plural("box") == "boxes"
  assert inflect.plural("church") == "churches"
  assert inflect.plural("wish") == "wishes"
  assert inflect.plural("bus") == "buses"
  assert inflect.plural("story") == "stories"
  assert inflect.plural("day") == "days"
  assert inflect.plural("toy") == "toys"
  assert inflect.plural("artifact") == "artifacts"
  assert inflect.plural("leaf") == "leaves"
  assert inflect.plural("sheep") == "sheep"
  assert inflect.plural("Person") == "People"
  assert inflect.plural("Story") == "Stories"
}

pub fn number_test() {
  assert inflect.number(0) == "0"
  assert inflect.number(999) == "999"
  assert inflect.number(1000) == "1,000"
  assert inflect.number(1_234_567) == "1,234,567"
  assert inflect.number(-45_000) == "-45,000"
  assert inflect.number_with(1_234_567, ".") == "1.234.567"
}

pub fn ordinal_test() {
  assert inflect.ordinal(1) == "1st"
  assert inflect.ordinal(2) == "2nd"
  assert inflect.ordinal(3) == "3rd"
  assert inflect.ordinal(4) == "4th"
  assert inflect.ordinal(11) == "11th"
  assert inflect.ordinal(12) == "12th"
  assert inflect.ordinal(13) == "13th"
  assert inflect.ordinal(21) == "21st"
  assert inflect.ordinal(112) == "112th"
  assert inflect.ordinal(102) == "102nd"
}

pub fn lists_test() {
  assert inflect.and_list([]) == ""
  assert inflect.and_list(["Ana"]) == "Ana"
  assert inflect.and_list(["Ana", "Luis"]) == "Ana and Luis"
  assert inflect.and_list(["Ana", "Luis", "Mei"]) == "Ana, Luis and Mei"
  assert inflect.or_list(["red", "blue"]) == "red or blue"
  assert inflect.join_last(["a", "b", "c"], " & ") == "a, b & c"
}

pub fn truncate_test() {
  assert inflect.truncate("Sea and Sky", 20) == "Sea and Sky"
  assert inflect.truncate("Sea and Sky", 8) == "Sea and…"
  assert inflect.truncate("Sea and Sky", 5) == "Sea…"
  assert inflect.truncate("año nuevo", 4) == "año…"
}

pub fn columns_test() {
  assert inflect.columns([["Chapter", "Words"], ["Sea", "1,200"], ["Sky"]])
    == "Chapter  Words\nSea      1,200\nSky"
}

pub fn columns_aligned_test() {
  assert inflect.columns_aligned(
      [["Chapter", "Words"], ["Sea", "1,200"], ["Sky", "80"]],
      [inflect.Left, inflect.Right],
    )
    == "Chapter  Words\nSea      1,200\nSky         80"
}

pub fn fill_test() {
  assert inflect.fill("{count} left in {book}", [
      #("count", "3"),
      #("book", "Sea"),
    ])
    == Ok("3 left in Sea")
  assert inflect.fill("{{literal}} and { name }", [#("name", "Ana")])
    == Ok("{literal} and Ana")
  assert inflect.fill("Hi {who}", []) == Error(inflect.UnknownName("who"))
  assert inflect.fill("Hi {who", [#("who", "x")]) == Error(inflect.Unclosed)
  assert inflect.fill("año ✓", []) == Ok("año ✓")
}
