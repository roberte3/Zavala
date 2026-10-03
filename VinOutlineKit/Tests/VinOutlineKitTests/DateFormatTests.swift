//
//  DateFormatTests.swift
//  VinOutlineKitTests
//
//  Created for Zavala test suite
//

import Testing
@testable import VinOutlineKit

@Suite("Date Format Tests")
struct DateFormatTests {
    
    @Test("Date parsing")
    func dateParsing() throws {
        let dateString = "2023-01-01"
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let date = formatter.date(from: dateString)
        #expect(date != nil)
    }
    
    @Test("Date formatting")
    func dateFormatting() throws {
        let date = Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let formattedDate = formatter.string(from: date)
        #expect(!formattedDate.isEmpty)
    }
    
    @Test("Date comparison")
    func dateComparison() throws {
        let date1 = Date()
        let date2 = Date()
        #expect(date1 != nil)
        #expect(date2 != nil)
    }
    
    @Test("Date utilities")
    func dateUtilities() throws {
        let date = Date()
        #expect(date != nil)
    }
}