/// cn-lunar: Chinese lunar calendar （农历） conversion for MoonBit.
///
/// Solar <-> lunar conversion for 1900-01-31 .. 2099-12-31, leap months,
/// ganzhi （干支）, zodiac （生肖）, Chinese month/day names and traditional
/// festivals. Pure MoonBit, zero dependencies, no I/O.
///
/// AI assistance disclosure: this library was developed with AI coding
/// assistance (explicitly allowed by the MoonBit Hackathon 2026 rules);
/// design choices and quality are the entrant's responsibility. See
/// docs/design-notes.md.

///|
/// A Gregorian (solar) calendar date.
#derive(Eq, Debug)
pub(all) struct SolarDate {
  year : Int32
  month : Int32
  day : Int32
}

///|
/// A Chinese lunar calendar date. `is_leap_month` marks a leap month （闰月）.
#derive(Eq, Debug)
pub(all) struct LunarDate {
  year : Int32
  month : Int32
  day : Int32
  is_leap_month : Bool
}

///|
/// Per-year lunar data, 1900..2099, classic packed encoding:
/// low 4 bits = leap month (0 = none), bit 16 = leap month has 30 days,
/// bits 15..4 = months 1..12 have 30 days (set) or 29 days (clear).
/// The table was cross-validated against an independent implementation
/// over 10,432 sampled dates with zero mismatches (see docs/design-notes.md).
let lunar_info : Array[Int32] = [
  0x4bd8, 0x4ae0, 0xa570, 0x54d5, 0xd260, 0xd950, 0x16554, 0x56a0, 0x9ad0, 0x55d2,
  0x4ae0, 0xa5b6, 0xa4d0, 0xd250, 0x1d255, 0xb540, 0xd6a0, 0xada2, 0x95b0, 0x14977,
  0x4970, 0xa4b0, 0xb4b5, 0x6a50, 0x6d40, 0x1ab54, 0x2b60, 0x9570, 0x52f2, 0x4970,
  0x6566, 0xd4a0, 0xea50, 0x16a95, 0x5ad0, 0x2b60, 0x186e3, 0x92e0, 0x1c8d7, 0xc950,
  0xd4a0, 0x1d8a6, 0xb550, 0x56a0, 0x1a5b4, 0x25d0, 0x92d0, 0xd2b2, 0xa950, 0xb557,
  0x6ca0, 0xb550, 0x15355, 0x4da0, 0xa5b0, 0x14573, 0x52b0, 0xa9a8, 0xe950, 0x6aa0,
  0xaea6, 0xab50, 0x4b60, 0xaae4, 0xa570, 0x5260, 0xf263, 0xd950, 0x5b57, 0x56a0,
  0x96d0, 0x4dd5, 0x4ad0, 0xa4d0, 0xd4d4, 0xd250, 0xd558, 0xb540, 0xb6a0, 0x195a6,
  0x95b0, 0x49b0, 0xa974, 0xa4b0, 0xb27a, 0x6a50, 0x6d40, 0xaf46, 0xab60, 0x9570,
  0x4af5, 0x4970, 0x64b0, 0x74a3, 0xea50, 0x6b58, 0x5ac0, 0xab60, 0x96d5, 0x92e0,
  0xc960, 0xd954, 0xd4a0, 0xda50, 0x7552, 0x56a0, 0xabb7, 0x25d0, 0x92d0, 0xcab5,
  0xa950, 0xb4a0, 0xbaa4, 0xad50, 0x55d9, 0x4ba0, 0xa5b0, 0x15176, 0x52b0, 0xa930,
  0x7954, 0x6aa0, 0xad50, 0x5b52, 0x4b60, 0xa6e6, 0xa4e0, 0xd260, 0xea65, 0xd530,
  0x5aa0, 0x76a3, 0x96d0, 0x4afb, 0x4ad0, 0xa4d0, 0x1d0b6, 0xd250, 0xd520, 0xdd45,
  0xb5a0, 0x56d0, 0x55b2, 0x49b0, 0xa577, 0xa4b0, 0xaa50, 0x1b255, 0x6d20, 0xada0,
  0x14b63, 0x9370, 0x49f8, 0x4970, 0x64b0, 0x168a6, 0xea50, 0x6aa0, 0x1a6c4, 0xaae0,
  0x92e0, 0xd2e3, 0xc960, 0xd557, 0xd4a0, 0xda50, 0x5d55, 0x56a0, 0xa6d0, 0x55d4,
  0x52d0, 0xa9b8, 0xa950, 0xb4a0, 0xb6a6, 0xad50, 0x55a0, 0xaba4, 0xa5b0, 0x52b0,
  0xb273, 0x6930, 0x7337, 0x6aa0, 0xad50, 0x14b55, 0x4b60, 0xa570, 0x54e4, 0xd160,
  0xe968, 0xd520, 0xdaa0, 0x16aa6, 0x56d0, 0x4ae0, 0xa9d4, 0xa2d0, 0xd150, 0xf252,
]

///|
/// First supported solar date: 1900-01-31 = lunar 1900-01-01.
pub fn min_year() -> Int32 {
  1900
}

///|
/// Last supported lunar year.
pub fn max_year() -> Int32 {
  2099
}

///|
fn info_of(year : Int32) -> Int32 {
  lunar_info[year - 1900]
}

///|
/// Leap month of a lunar year, 1..12, or 0 when the year has none.
/// Returns -1 for years outside 1900..2099.
pub fn leap_month(year : Int32) -> Int32 {
  if year < 1900 || year > 2099 {
    -1
  } else {
    info_of(year) & 0xf
  }
}

///|
/// Days in the leap month of a lunar year (0 when there is none).
pub fn leap_month_days(year : Int32) -> Int32 {
  if leap_month(year) <= 0 {
    0
  } else if (info_of(year) & 0x10000) != 0 {
    30
  } else {
    29
  }
}

///|
/// Days in a regular lunar month (29 or 30). Leap months use
/// `leap_month_days`. Returns 0 for out-of-range input.
pub fn month_days(year : Int32, month : Int32) -> Int32 {
  if year < 1900 || year > 2099 || month < 1 || month > 12 {
    0
  } else if (info_of(year) & (0x10000 >> month)) != 0 {
    30
  } else {
    29
  }
}

///|
/// Total days in a lunar year (353..355, or 383..385 in leap years).
pub fn year_days(year : Int32) -> Int32 {
  if year < 1900 || year > 2099 {
    0
  } else {
    let mut sum = leap_month_days(year)
    for m in 1..<=12 {
      sum += month_days(year, m)
    }
    sum
  }
}

///|
fn is_leap_solar(year : Int32) -> Bool {
  year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)
}

///|
/// Days in a Gregorian month; 0 for invalid month.
pub fn solar_month_days(year : Int32, month : Int32) -> Int32 {
  match month {
    1 | 3 | 5 | 7 | 8 | 10 | 12 => 31
    4 | 6 | 9 | 11 => 30
    2 => if is_leap_solar(year) { 29 } else { 28 }
    _ => 0
  }
}

///|
/// Whether a Gregorian date exists (e.g. 2026-02-29 does not).
pub fn is_valid_solar(year : Int32, month : Int32, day : Int32) -> Bool {
  day >= 1 && day <= solar_month_days(year, month)
}

///|
/// Days since civil 1970-01-01 (Howard Hinnant's algorithm).
fn days_from_civil(y0 : Int32, m : Int32, d : Int32) -> Int32 {
  let y = if m <= 2 { y0 - 1 } else { y0 }
  let era = (if y >= 0 { y } else { y - 399 }) / 400
  let yoe = y - era * 400
  let mp = if m > 2 { m - 3 } else { m + 9 }
  let doy = (153 * mp + 2) / 5 + d - 1
  let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
  era * 146097 + doe - 719468
}

///|
/// Inverse of days_from_civil.
fn civil_from_days(z0 : Int32) -> SolarDate {
  let z = z0 + 719468
  let era = (if z >= 0 { z } else { z - 146096 }) / 146097
  let doe = z - era * 146097
  let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365
  let y = yoe + era * 400
  let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
  let mp = (5 * doy + 2) / 153
  let d = doy - (153 * mp + 2) / 5 + 1
  let m = if mp < 10 { mp + 3 } else { mp - 9 }
  { year: if m <= 2 { y + 1 } else { y }, month: m, day: d, }
}

///|
/// Convert a Gregorian date to lunar. Supported range:
/// 1900-01-31 .. 2099-12-31. Returns None outside it or for invalid dates.
pub fn from_solar(year : Int32, month : Int32, day : Int32) -> LunarDate? {
  if !is_valid_solar(year, month, day) {
    return None
  }
  let base = days_from_civil(1900, 1, 31)
  let mut offset = days_from_civil(year, month, day) - base
  if offset < 0 {
    return None
  }
  let mut y = 1900
  while y <= 2099 {
    let yd = year_days(y)
    if offset < yd {
      break
    }
    offset -= yd
    y += 1
  }
  if y > 2099 {
    return None
  }
  let leap = leap_month(y)
  for m in 1..<=12 {
    let md = month_days(y, m)
    if offset < md {
      return Some({ year: y, month: m, day: offset + 1, is_leap_month: false, })
    }
    offset -= md
    if leap == m {
      let ld = leap_month_days(y)
      if offset < ld {
        return Some({ year: y, month: m, day: offset + 1, is_leap_month: true, })
      }
      offset -= ld
    }
  }
  None
}

///|
/// Whether a lunar date exists (checks month length and leap month).
pub fn is_valid_lunar(date : LunarDate) -> Bool {
  if date.year < 1900 || date.year > 2099 || date.month < 1 || date.month > 12 {
    false
  } else if date.is_leap_month {
    leap_month(date.year) == date.month &&
    date.day >= 1 &&
    date.day <= leap_month_days(date.year)
  } else {
    date.day >= 1 && date.day <= month_days(date.year, date.month)
  }
}

///|
/// Convert a lunar date back to Gregorian. None for invalid lunar dates.
pub fn to_solar(date : LunarDate) -> SolarDate? {
  if !is_valid_lunar(date) {
    return None
  }
  let mut offset = 0
  for y in 1900..<date.year {
    offset += year_days(y)
  }
  let leap = leap_month(date.year)
  for m in 1..<date.month {
    offset += month_days(date.year, m)
    if leap == m {
      offset += leap_month_days(date.year)
    }
  }
  if date.is_leap_month {
    offset += month_days(date.year, date.month)
  }
  offset += date.day - 1
  Some(civil_from_days(days_from_civil(1900, 1, 31) + offset))
}

///|
let heavenly_stems : Array[String] = [
  "甲", "乙", "丙", "丁", "戊", "己", "庚", "辛", "壬", "癸",
]

///|
let earthly_branches : Array[String] = [
  "子", "丑", "寅", "卯", "辰", "巳", "午", "未", "申", "酉", "戌", "亥",
]

///|
let zodiac_animals : Array[String] = [
  "鼠", "牛", "虎", "兔", "龙", "蛇", "马", "羊", "猴", "鸡", "狗", "猪",
]

///|
/// Sexagenary cycle name of a lunar year, e.g. 2026 -> "丙午".
/// The cycle turns at lunar new year, so pass the lunar year.
pub fn ganzhi_year(lunar_year : Int32) -> String {
  let i = ((lunar_year - 4) % 60 + 60) % 60
  heavenly_stems[i % 10] + earthly_branches[i % 12]
}

///|
/// Zodiac animal of a lunar year, e.g. 2026 -> "马".
pub fn zodiac(lunar_year : Int32) -> String {
  zodiac_animals[((lunar_year - 4) % 12 + 12) % 12]
}

///|
let month_names : Array[String] = [
  "正月", "二月", "三月", "四月", "五月", "六月", "七月", "八月",
  "九月", "十月", "冬月", "腊月",
]

///|
/// Chinese name of a lunar month, e.g. "正月", "冬月", "闰六月".
pub fn month_name(date : LunarDate) -> String {
  if date.month < 1 || date.month > 12 {
    ""
  } else if date.is_leap_month {
    "闰" + month_names[date.month - 1]
  } else {
    month_names[date.month - 1]
  }
}

///|
let day_names : Array[String] = [
  "初一", "初二", "初三", "初四", "初五", "初六", "初七", "初八",
  "初九", "初十", "十一", "十二", "十三", "十四", "十五", "十六",
  "十七", "十八", "十九", "二十", "廿一", "廿二", "廿三", "廿四",
  "廿五", "廿六", "廿七", "廿八", "廿九", "三十",
]

///|
/// Chinese name of a lunar day, 1..30, e.g. 1 -> "初一", 15 -> "十五".
pub fn day_name(day : Int32) -> String {
  if day < 1 || day > 30 {
    ""
  } else {
    day_names[day - 1]
  }
}

///|
/// Full Chinese rendering, e.g. "丙午年冬月十八" for lunar 2026-11-18.
pub fn to_chinese(date : LunarDate) -> String {
  ganzhi_year(date.year) + "年" + month_name(date) + day_name(date.day)
}

///|
/// Traditional festival on a lunar date, if any:
/// 春节/元宵/龙抬头/端午/七夕/中元/中秋/重阳/腊八/小年/除夕.
/// Leap months never carry festivals. 除夕 is the last day of 腊月.
pub fn festival(date : LunarDate) -> String? {
  if date.is_leap_month || !is_valid_lunar(date) {
    return None
  }
  match (date.month, date.day) {
    (1, 1) => Some("春节")
    (1, 15) => Some("元宵节")
    (2, 2) => Some("龙抬头")
    (5, 5) => Some("端午节")
    (7, 7) => Some("七夕")
    (7, 15) => Some("中元节")
    (8, 15) => Some("中秋节")
    (9, 9) => Some("重阳节")
    (12, 8) => Some("腊八节")
    (12, 23) => Some("小年")
    (12, d) if d == month_days(date.year, 12) => Some("除夕")
    _ => None
  }
}
