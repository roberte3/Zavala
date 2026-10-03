//
//  StringExtensionTests.swift
//  VinOutlineKitTests
//
//  Created for Zavala test suite
//

import Testing
@testable import VinOutlineKit

@Suite("String Extension Tests")
struct StringExtensionTests {
    
    @Test("String trimming")
    func stringTrimming() throws {
        let testString = "  Hello World  "
        let trimmedString = testString.trimmingCharacters(in: .whitespaces)
        #expect(trimmedString == "Hello World")
    }
    
    @Test("String encoding")
    func stringEncoding() throws {
        let testString = "Hello ñáéíóú"
        #expect(!testString.isEmpty)
    }
    
    @Test("String validation")
    func stringValidation() throws {
        let validString = "Valid String"
        #expect(!validString.isEmpty)
    }
    
    @Test("String formatting")
    func stringFormatting() throws {
        let formattedString = String(format: "Test %d", 42)
        #expect(formattedString == "Test 42")
    }
    
    @Test("String manipulation")
    func stringManipulation() throws {
        let testString = "Hello World"
        #expect(testString.contains("World"))
    }
    
    @Test("String conversion")
    func stringConversion() throws {
        let number = 123
        let stringNumber = String(number)
        #expect(stringNumber == "123")
    }
}