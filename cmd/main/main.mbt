///|
/// Runnable demo: convert a few well-known solar dates to lunar.
/// Run with `moon run cmd/main` from the project root.
fn main {
  let samples = [
    (2026, 2, 17, "2026 春节"),
    (2026, 9, 25, "2026 中秋"),
    (2026, 12, 26, "today-ish"),
    (1949, 10, 1, "开国大典"),
    (2023, 3, 22, "闰二月初一"),
  ]
  for (y, m, d, label) in samples {
    match @lunar.from_solar(y, m, d) {
      Some(lunar) =>
        println(
          "\{y}-\{m}-\{d} (\{label}) = \{@lunar.to_chinese(lunar)} \{@lunar.zodiac(lunar.year)}年",
        )
      None => println("\{y}-\{m}-\{d} out of range")
    }
  }
  // Round-trip check printed for the demo.
  let lunar : @lunar.LunarDate = {
    year: 2026,
    month: 1,
    day: 1,
    is_leap_month: false,
  }
  match @lunar.to_solar(lunar) {
    Some(s) => println("农历2026正月初一 = \{s.year}-\{s.month}-\{s.day}")
    None => println("invalid lunar date")
  }
}
