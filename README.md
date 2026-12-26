# cn-lunar

Chinese lunar calendar （农历） conversion for [MoonBit](https://www.moonbitlang.com/):
solar ↔ lunar dates, leap months, ganzhi （干支）, zodiac （生肖）, Chinese
month/day names, and traditional festivals. Pure MoonBit, zero dependencies,
no I/O — runs on wasm, wasm-gc, JavaScript, and native targets.

中文文档：[README.zh-CN.md](README.zh-CN.md)

## Why

MoonBit's ecosystem has date/time libraries and even a moon-phase scorer, but
no Chinese lunar calendar （农历） package on mooncakes.io (checked 2026-12-26).
Lunar dates drive festivals, birthdays, and scheduling across Chinese-speaking
users, so this fills a basic gap with a small, well-tested library.

## Install

```bash
moon add goodgoodstudy786/cn-lunar
```

## Quickstart

```moonbit
fn main {
  match @cn-lunar.from_solar(2026, 2, 17) {
    Some(lunar) =>
      println(@cn-lunar.to_chinese(lunar)) // 丙午年正月初一
    None => println("out of range")
  }
}
```

Run the bundled demo:

```bash
moon run cmd/main
# 2026-2-17 (2026 春节) = 丙午年正月初一 马年
# 2026-9-25 (2026 中秋) = 丙午年八月十五 马年
# ...
```

## API

| Function | Description |
|---|---|
| `from_solar(year, month, day) -> LunarDate?` | Gregorian → lunar. Range 1900-01-31 .. end of lunar 2099. |
| `to_solar(LunarDate) -> SolarDate?` | Lunar → Gregorian. |
| `is_valid_solar / is_valid_lunar` | Date existence checks (leap years, leap months, month lengths). |
| `leap_month(year) -> Int` | Leap month 1..12, 0 = none, -1 = out of range. |
| `month_days / leap_month_days / year_days` | Month/year lengths. |
| `ganzhi_year(lunar_year) -> String` | Sexagenary name, e.g. `2026 -> "丙午"`. |
| `zodiac(lunar_year) -> String` | Zodiac animal, e.g. `2026 -> "马"`. |
| `month_name / day_name / to_chinese` | e.g. `"闰六月"`, `"十五"`, `"丙午年冬月十八"`. |
| `festival(LunarDate) -> String?` | 春节/元宵/端午/中秋/除夕 etc. Leap months carry none. |

All conversion functions return `Option` instead of raising: invalid or
out-of-range input is `None`, never a crash.

## Correctness

The per-year packed data table (1900–2099) was cross-validated against an
independent implementation over 10,432 sampled dates with zero mismatches,
and the test suite covers known festival dates, leap months （闰二月 2023,
闰六月 2025), round-trips, and invalid input:

```bash
moon check --deny-warn
moon test --deny-warn   # 7 tests, all passing
```

## AI assistance disclosure

This project was developed with AI coding assistance, as explicitly allowed
by the MoonBit Hackathon 2026 rules ("AI 可参与代码生成、接口设计、测试和文档，
但参赛者必须能够解释技术选择并对最终质量负责"). Design decisions are
documented in [docs/design-notes.md](docs/design-notes.md).

## License

MIT
