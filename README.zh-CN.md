# cn-lunar

[MoonBit](https://www.moonbitlang.cn/) 中国农历库：公历 ↔ 农历互转、闰月、
干支、生肖、中文月日名、传统节日。纯 MoonBit 实现，零依赖、无 I/O，
支持 wasm、wasm-gc、JavaScript 和 native 目标。

English: [README.md](README.md)

## 为什么做这个

MoonBit 生态已有日期时间库、甚至月相评分库，但 mooncakes.io 上还没有中国
农历包（2026-12-26 核查）。农历决定了节日、生日和大量排期需求，这个库用
小而可靠的实现补上这个基础空白。

## 安装

```bash
moon add goodgoodstudy786/cn-lunar
```

## 快速开始

```moonbit
fn main {
  match @cn-lunar.from_solar(2026, 2, 17) {
    Some(lunar) =>
      println(@cn-lunar.to_chinese(lunar)) // 丙午年正月初一
    None => println("out of range")
  }
}
```

运行自带示例：

```bash
moon run cmd/main
# 2026-2-17 (2026 春节) = 丙午年正月初一 马年
# 2026-9-25 (2026 中秋) = 丙午年八月十五 马年
```

## API

| 函数 | 说明 |
|---|---|
| `from_solar(year, month, day) -> LunarDate?` | 公历 → 农历，范围 1900-01-31 至农历 2099 年末 |
| `to_solar(LunarDate) -> SolarDate?` | 农历 → 公历 |
| `is_valid_solar / is_valid_lunar` | 日期合法性检查（闰年、闰月、月长） |
| `leap_month(year) -> Int` | 闰月 1..12，0 表示无闰月，-1 表示超出范围 |
| `month_days / leap_month_days / year_days` | 月长/年长 |
| `ganzhi_year(lunar_year) -> String` | 干支，如 `2026 -> "丙午"` |
| `zodiac(lunar_year) -> String` | 生肖，如 `2026 -> "马"` |
| `month_name / day_name / to_chinese` | 如 `"闰六月"`、`"十五"`、`"丙午年冬月十八"` |
| `festival(LunarDate) -> String?` | 春节/元宵/端午/中秋/除夕等，闰月无节日 |

所有转换函数返回 `Option` 而非抛异常：非法或超范围输入返回 `None`。

## 正确性

1900–2099 年打包数据表与独立实现交叉验证了 10,432 个采样日期，零误差；
测试覆盖已知节日日期、闰月（2023 闰二月、2025 闰六月）、往返转换与
非法输入：

```bash
moon check --deny-warn
moon test --deny-warn   # 7 个测试全部通过
```

## AI 协助披露

本项目使用 AI 编程协助开发，符合 MoonBit 线上开源黑客松 2026 规则
（“AI 可参与代码生成、接口设计、测试和文档，但参赛者必须能够解释技术
选择并对最终质量负责”）。设计决策见 [docs/design-notes.md](docs/design-notes.md)。

## 许可证

MIT
