///|
/// Tests for cn-lunar. Expected values cross-checked against an
/// independent implementation and well-known festival dates.
test "solar to lunar: known dates" {
  let cases : Array[(Int32, Int32, Int32, Int32, Int32, Int32, Bool)] = [
    (1900, 1, 31, 1900, 1, 1, false), // first supported day
    (1949, 10, 1, 1949, 8, 10, false), // 开国大典
    (1997, 7, 1, 1997, 5, 27, false),
    (2000, 1, 1, 1999, 11, 25, false),
    (2023, 3, 22, 2023, 2, 1, true), // 闰二月初一
    (2024, 2, 10, 2024, 1, 1, false), // 春节
    (2025, 1, 29, 2025, 1, 1, false),
    (2025, 7, 25, 2025, 6, 1, true), // 闰六月初一
    (2026, 2, 17, 2026, 1, 1, false),
    (2026, 6, 19, 2026, 5, 5, false), // 端午
    (2026, 9, 25, 2026, 8, 15, false), // 中秋
    (2026, 12, 26, 2026, 11, 18, false),
    (2049, 10, 1, 2049, 9, 5, false),
    (2099, 12, 31, 2099, 11, 20, false), // last supported day
  ]
  for (sy, sm, sd, ly, lm, ld, leap) in cases {
    let got = from_solar(sy, sm, sd)
    assert_eq(got, Some({ year: ly, month: lm, day: ld, is_leap_month: leap, }))
  }
}

///|
test "lunar to solar: round trip" {
  let dates : Array[LunarDate] = [
    { year: 1900, month: 1, day: 1, is_leap_month: false, },
    { year: 2023, month: 2, day: 1, is_leap_month: true, },
    { year: 2025, month: 6, day: 15, is_leap_month: true, },
    { year: 2026, month: 12, day: 29, is_leap_month: false, },
    { year: 2099, month: 11, day: 20, is_leap_month: false, },
  ]
  for lunar in dates {
    match to_solar(lunar) {
      Some(s) => assert_eq(from_solar(s.year, s.month, s.day), Some(lunar))
      None => assert_true(false)
    }
  }
  // 2026 春节 is 2026-02-17.
  assert_eq(
    to_solar({ year: 2026, month: 1, day: 1, is_leap_month: false, }),
    Some({ year: 2026, month: 2, day: 17, }),
  )
}

///|
test "invalid and out-of-range input" {
  assert_eq(from_solar(1900, 1, 30), None) // before range
  assert_eq(from_solar(2100, 3, 1), None) // after lunar 2099 ends
  assert_eq(from_solar(2026, 2, 29), None) // 2026 is not a leap year
  assert_eq(from_solar(2026, 13, 1), None)
  assert_eq(from_solar(2026, 4, 31), None)
  assert_true(is_valid_solar(2024, 2, 29))
  // 2026 has no leap month.
  assert_eq(leap_month(2026), 0)
  assert_eq(
    to_solar({ year: 2026, month: 6, day: 1, is_leap_month: true, }),
    None,
  )
  // Day 31 never exists in a lunar month.
  assert_eq(
    to_solar({ year: 2026, month: 1, day: 31, is_leap_month: false, }),
    None,
  )
}

///|
test "leap months and year lengths" {
  assert_eq(leap_month(2023), 2)
  assert_eq(leap_month(2025), 6)
  assert_eq(leap_month(1899), -1)
  assert_eq(leap_month(2100), -1)
  let yd = year_days(2025)
  assert_true(yd >= 383 && yd <= 385)
  let yd2 = year_days(2026)
  assert_true(yd2 >= 353 && yd2 <= 355)
  for y in 1900..<=2099 {
    let total = year_days(y)
    assert_true(total >= 353 && total <= 385)
    for m in 1..<=12 {
      let md = month_days(y, m)
      assert_true(md == 29 || md == 30)
    }
  }
}

///|
test "ganzhi and zodiac" {
  assert_eq(ganzhi_year(2026), "丙午")
  assert_eq(zodiac(2026), "马")
  assert_eq(ganzhi_year(2024), "甲辰")
  assert_eq(zodiac(2024), "龙")
  assert_eq(ganzhi_year(1984), "甲子")
  assert_eq(zodiac(1984), "鼠")
  assert_eq(ganzhi_year(1949), "己丑")
  assert_eq(zodiac(1949), "牛")
}

///|
test "chinese names" {
  assert_eq(day_name(1), "初一")
  assert_eq(day_name(15), "十五")
  assert_eq(day_name(21), "廿一")
  assert_eq(day_name(30), "三十")
  assert_eq(day_name(0), "")
  assert_eq(
    month_name({ year: 2025, month: 6, day: 1, is_leap_month: true, }),
    "闰六月",
  )
  assert_eq(
    month_name({ year: 2026, month: 11, day: 18, is_leap_month: false, }),
    "冬月",
  )
  assert_eq(
    to_chinese({ year: 2026, month: 11, day: 18, is_leap_month: false, }),
    "丙午年冬月十八",
  )
  assert_eq(
    to_chinese({ year: 2026, month: 1, day: 1, is_leap_month: false, }),
    "丙午年正月初一",
  )
}

///|
test "festivals" {
  assert_eq(
    festival({ year: 2026, month: 1, day: 1, is_leap_month: false, }),
    Some("春节"),
  )
  assert_eq(
    festival({ year: 2026, month: 8, day: 15, is_leap_month: false, }),
    Some("中秋节"),
  )
  assert_eq(
    festival({ year: 2026, month: 5, day: 5, is_leap_month: false, }),
    Some("端午节"),
  )
  // 除夕 = last day of 腊月， whatever its length.
  let last = month_days(2026, 12)
  assert_eq(
    festival({ year: 2026, month: 12, day: last, is_leap_month: false, }),
    Some("除夕"),
  )
  // Ordinary day and leap-month day carry no festival.
  assert_eq(
    festival({ year: 2026, month: 3, day: 3, is_leap_month: false, }),
    None,
  )
  assert_eq(
    festival({ year: 2025, month: 6, day: 1, is_leap_month: true, }),
    None,
  )
}
