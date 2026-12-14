@testable import Parse3339
import Testing

@Suite struct UnixTimeTests {
    @Test func `Unix time at midnight for every four-digit Gregorian date`() {
        // 0000-01-01 precedes the Unix epoch by 719,528 days.
        var expected: Int64 = -719_528 * 86400

        for year in 0 ... 9999 {
            let isLeapYear = year.isMultiple(of: 4) && (!year.isMultiple(of: 100) || year.isMultiple(of: 400))
            let monthLengths = [31, isLeapYear ? 29 : 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

            for (monthIndex, monthLength) in monthLengths.enumerated() {
                let month = monthIndex + 1
                for day in 1 ... monthLength {
                    let parts = Parts(
                        year: year,
                        month: month,
                        day: day,
                        hour: 0,
                        minute: 0,
                        second: 0,
                        secondFraction: 0,
                        secondFractionDigits: 0,
                        zone: 0,
                        consumedBytes: 20,
                    )
                    let actual = parts.unixTime
                    guard actual == expected else {
                        Issue.record("For year \(year), month \(month), day \(day), expected \(expected) but got \(actual).")
                        return
                    }
                    expected += 86400
                }
            }
        }
    }
}
