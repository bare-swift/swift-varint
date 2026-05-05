// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import Varint

@Suite("VarintError")
struct VarintErrorTests {
    @Test("VarintError is Sendable, Equatable, Error")
    func conformances() {
        let a: VarintError = .truncated
        let b: VarintError = .truncated
        let c: VarintError = .overflow
        #expect(a == b)
        #expect(a != c)
        let _: any Error = a
        let _: any Sendable = a
    }
}
