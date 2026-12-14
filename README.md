[![Build](https://github.com/juri/Parse3339/actions/workflows/build.yml/badge.svg)](https://github.com/juri/Parse3339/actions/workflows/build.yml)
[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fjuri%2FParse3339%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/juri/Parse3339)
[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fjuri%2FParse3339%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/juri/Parse3339)

# Parse3339

Parse3339 is a fast [RFC 3339] time stamp parser written in pure Swift.

RFC 3339 specifies the commonly used subset of ISO 8601 suitable for time stamps. This parser restricts the subset even further. The following are the formats supported by Parse3339:

- `2023-07-09T13:14:00+03:00`
- `2023-07-09T13:14:00.2+03:00`
- `2023-07-09T13:14:00Z`
- `2023-07-09T13:14:00.2Z`

There's nothing to configure, and it's all in just file in case you want to copy it over instead of using it as a package.

[RFC 3339]: https://www.rfc-editor.org/rfc/rfc3339

## Usage

```swift
import Parse3339

let s = "2023-07-09T13:14:00+03:00"
guard let parts = Parse3339::parse(s) else {
    return
}
let date = parts.date
print(date.timeIntervalSinceReferenceDate)
// output: 710590440.0
```

There are variants of `parse` for `String`, `Substring` and `Span<UInt8>`. By default `parse` parses the start of the string and allows trailing data. If you don't want to allow trailing data, you can specify `requireFullConsumption`:

```swift
Parse3339::parse(s, requireFullConsumption: true)
```

There's a helper function you can use with Foundation's `JSONDecoder`:

```swift
import Parse3339

let decoder = JSONDecoder()
decoder.dateDecodingStrategy = .custom(Parse3339::parseFromDecoder(_:))
```

Parse3339 ships with Foundation integration (`Date`, `DateComponents`) enabled by default, but they can be disabled by disabling the `WithFoundation` trait. The parsing itself uses only Swift standard library types.

For `Package.swift` snippets and documentation, visit the [Swift Package Index page](https://swiftpackageindex.com/juri/Parse3339).

## Speed and memory usage

Parse3339 is pleasantly fast and stingy with memory usage. The package has benchmarks:

```sh
swift package benchmark
```

To measure parsing without date conversion, run the parser-only benchmarks:

```sh
swift package benchmark --filter 'Parse with Parse3339 \((String|Span) only\)' --metric wallClock --metric throughput --scale
```

These benchmarks use 8,192 timestamps with varying dates, fractional precision, and time zones. They measure the `String` and byte-span entry points separately.

There are also benchmarks that parse the same string using Foundation's `DateFormatter`, Foundation's `ISO8601DateFormatter`, Parse3339 creating a `Date` with Foundation's `DateComponents` and `Calendar`, and Parse3339 creating a `Date` with standard Unix functions.

Output from one run (macOS 27.2.1, MacBook Pro M5):

### Parse with DateFormatter

| Metric                         |        p0 |       p25 |       p50 |       p75 |       p90 |       p99 |      p100 |   Samples |
|:-------------------------------|----------:|----------:|----------:|----------:|----------:|----------:|----------:|----------:|
| Free (total) *                 |      1061 |      1061 |      1061 |      1061 |      1061 |      1061 |      1063 |    100000 |
| Instructions (K) *             |      2156 |      2157 |      2157 |      2157 |      2159 |      2177 |      2361 |    100000 |
| Malloc (bytes total) *         |    232713 |    232831 |    232831 |    232831 |    232831 |    232831 |    237065 |    100000 |
| Malloc (total) *               |      1063 |      1063 |      1063 |      1063 |      1063 |      1063 |      1067 |    100000 |
| Malloc / free Δ *              |         2 |         2 |         2 |         2 |         2 |         2 |         6 |    100000 |
| Malloc / free Δ (bytes) *      |        99 |        99 |        99 |        99 |        99 |        99 |      4195 |    100000 |
| Memory (resident peak) (M)     |        16 |        20 |        24 |        28 |        30 |        32 |        32 |    100000 |
| Throughput (# / s) (K)         |        12 |        11 |        11 |        11 |        11 |         9 |         1 |    100000 |
| Time (total CPU) (ns) *        |     85375 |     92543 |     93247 |     94335 |     96383 |    108735 |    327250 |    100000 |
| Time (wall clock) (ns) *       |     84000 |     91135 |     91839 |     92927 |     94847 |    110591 |   1761458 |    100000 |

### Parse with ISO8601DateFormatter

| Metric                         |        p0 |       p25 |       p50 |       p75 |       p90 |       p99 |      p100 |   Samples |
|:-------------------------------|----------:|----------:|----------:|----------:|----------:|----------:|----------:|----------:|
| Free (total) *                 |      1239 |      1239 |      1239 |      1239 |      1239 |      1239 |      1239 |    100000 |
| Instructions (K) *             |      2639 |      2640 |      2640 |      2640 |      2642 |      2660 |      2994 |    100000 |
| Malloc (bytes total) *         |    330588 |    330751 |    330751 |    330751 |    330751 |    330751 |    331004 |    100000 |
| Malloc (total) *               |      1239 |      1239 |      1239 |      1239 |      1239 |      1239 |      1245 |    100000 |
| Malloc / free Δ *              |         0 |         0 |         0 |         0 |         0 |         0 |         6 |    100000 |
| Malloc / free Δ (bytes) *      |         0 |         0 |         0 |         0 |         0 |         0 |       416 |    100000 |
| Memory (resident peak) (M)     |        14 |        15 |        15 |        15 |        15 |        15 |        15 |    100000 |
| Throughput (# / s) (#)         |      9313 |      8647 |      8575 |      8495 |      8319 |      6815 |       121 |    100000 |
| Time (total CPU) (ns) *        |    108625 |    117119 |    118143 |    119295 |    121791 |    143999 |    516750 |    100000 |
| Time (wall clock) (ns) *       |    107375 |    115711 |    116735 |    117823 |    120255 |    146815 |   8279917 |    100000 |

### Parse with Parse3339 (DateComponents)

| Metric                         |        p0 |       p25 |       p50 |       p75 |       p90 |       p99 |      p100 |   Samples |
|:-------------------------------|----------:|----------:|----------:|----------:|----------:|----------:|----------:|----------:|
| Free (total) *                 |         1 |         1 |         1 |         1 |         1 |         1 |         1 |    100000 |
| Instructions (K) *             |         5 |         5 |         5 |         5 |         5 |         5 |        26 |    100000 |
| Malloc (bytes total) *         |       153 |       153 |       153 |       153 |       153 |       153 |       153 |    100000 |
| Malloc (total) *               |         1 |         1 |         1 |         1 |         1 |         1 |         1 |    100000 |
| Malloc / free Δ *              |         0 |         0 |         0 |         0 |         0 |         0 |         0 |    100000 |
| Malloc / free Δ (bytes) *      |         0 |         0 |         0 |         0 |         0 |         0 |         0 |    100000 |
| Memory (resident peak) (M)     |        13 |        13 |        13 |        13 |        13 |        13 |        13 |    100000 |
| Throughput (# / s) (K)         |      1848 |      1502 |      1500 |      1413 |      1334 |      1144 |        43 |    100000 |
| Time (total CPU) (ns) *        |      1791 |      2042 |      2083 |      2125 |      2167 |      2709 |     15833 |    100000 |
| Time (wall clock) (ns) *       |       541 |       666 |       667 |       708 |       750 |       875 |     23000 |    100000 |

### Parse with Parse3339 (Span only)

| Metric                         |        p0 |       p25 |       p50 |       p75 |       p90 |       p99 |      p100 |   Samples |
|:-------------------------------|----------:|----------:|----------:|----------:|----------:|----------:|----------:|----------:|
| Free (total) *                 |         0 |         0 |         0 |         0 |         0 |         0 |         0 |    100000 |
| Instructions *                 |       296 |       296 |       296 |       296 |       296 |       298 |       341 |    100000 |
| Malloc (bytes total) *         |         0 |         0 |         0 |         0 |         0 |         0 |         0 |    100000 |
| Malloc (total) *               |         0 |         0 |         0 |         0 |         0 |         0 |         0 |    100000 |
| Malloc / free Δ *              |         0 |         0 |         0 |         0 |         0 |         0 |         0 |    100000 |
| Malloc / free Δ (bytes) *      |         0 |         0 |         0 |         0 |         0 |         0 |         0 |    100000 |
| Memory (resident peak) (M)     |        12 |        12 |        12 |        12 |        12 |        12 |        12 |    100000 |
| Throughput (# / s) (M)         |       128 |       119 |       118 |       117 |       116 |        74 |        20 |    100000 |
| Time (total CPU) (ns) *        |         9 |        10 |        10 |        10 |        10 |        15 |        49 |    100000 |
| Time (wall clock) (ns) *       |         8 |         8 |         8 |         9 |         9 |        14 |        50 |    100000 |

### Parse with Parse3339 (String only)

| Metric                         |        p0 |       p25 |       p50 |       p75 |       p90 |       p99 |      p100 |   Samples |
|:-------------------------------|----------:|----------:|----------:|----------:|----------:|----------:|----------:|----------:|
| Free (total) *                 |         0 |         0 |         0 |         0 |         0 |         0 |         0 |    100000 |
| Instructions *                 |       357 |       358 |       358 |       358 |       358 |       362 |       383 |    100000 |
| Malloc (bytes total) *         |         0 |         0 |         0 |         0 |         0 |         0 |         0 |    100000 |
| Malloc (total) *               |         0 |         0 |         0 |         0 |         0 |         0 |         0 |    100000 |
| Malloc / free Δ *              |         0 |         0 |         0 |         0 |         0 |         0 |         0 |    100000 |
| Malloc / free Δ (bytes) *      |         0 |         0 |         0 |         0 |         0 |         0 |         0 |    100000 |
| Memory (resident peak) (M)     |        12 |        12 |        12 |        12 |        12 |        12 |        12 |    100000 |
| Throughput (# / s) (M)         |        98 |        91 |        89 |        87 |        84 |        66 |        17 |    100000 |
| Time (total CPU) (ns) *        |        11 |        12 |        13 |        13 |        13 |        17 |        38 |    100000 |
| Time (wall clock) (ns) *       |        10 |        11 |        11 |        12 |        12 |        15 |        58 |    100000 |

### Parse with Parse3339 (Unix time)

| Metric                         |        p0 |       p25 |       p50 |       p75 |       p90 |       p99 |      p100 |   Samples |
|:-------------------------------|----------:|----------:|----------:|----------:|----------:|----------:|----------:|----------:|
| Free (total) *                 |         0 |         0 |         0 |         0 |         0 |         0 |         0 |    100000 |
| Instructions (K) *             |         0 |         0 |         0 |         0 |         0 |         0 |        21 |    100000 |
| Malloc (bytes total) *         |         0 |         0 |         0 |         0 |         0 |         0 |         0 |    100000 |
| Malloc (total) *               |         0 |         0 |         0 |         0 |         0 |         0 |         0 |    100000 |
| Malloc / free Δ *              |         0 |         0 |         0 |         0 |         0 |         0 |         0 |    100000 |
| Malloc / free Δ (bytes) *      |         0 |         0 |         0 |         0 |         0 |         0 |         0 |    100000 |
| Memory (resident peak) (M)     |        12 |        12 |        12 |        12 |        12 |        12 |        12 |    100000 |
| Throughput (# / s) (K)         |      3003 |      2185 |      2001 |      2001 |      1845 |      1334 |        39 |    100000 |
| Time (total CPU) (ns) *        |      1582 |      1791 |      1833 |      1875 |      2000 |      2625 |     24167 |    100000 |
| Time (wall clock) (ns) *       |       333 |       458 |       500 |       500 |       542 |       750 |     25375 |    100000 |
