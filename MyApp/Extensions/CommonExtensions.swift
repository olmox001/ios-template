import Foundation

/// Extension for String utilities
extension String {
    var isValidEmail: Bool {
        let emailPattern = "^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Z|a-z]{2,}$"
        let regex = try? NSRegularExpression(pattern: emailPattern)
        return regex?.firstMatch(in: self, range: NSRange(self.startIndex..., in: self)) != nil
    }
    
    var isValidPhoneNumber: Bool {
        let phonePattern = "^[+]?[(]?[0-9]{1,4}[)]?[-\\s.]?[(]?[0-9]{1,4}[)]?[-\\s.]?[0-9]{1,9}$"
        let regex = try? NSRegularExpression(pattern: phonePattern)
        return regex?.firstMatch(in: self, range: NSRange(self.startIndex..., in: self)) != nil
    }
    
    func truncated(to length: Int, trailing: String = "...") -> String {
        if self.count > length {
            return String(self.prefix(length)) + trailing
        }
        return self
    }
}

/// Extension for Date utilities
extension Date {
    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }
    
    var isYesterday: Bool {
        Calendar.current.isDateInYesterday(self)
    }
    
    var isTomorrow: Bool {
        Calendar.current.isDateInTomorrow(self)
    }
    
    func formatted(style: DateFormatter.Style) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = style
        return formatter.string(from: self)
    }
}

/// Extension for Array utilities
extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
    
    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}

/// Extension for CGSize utilities
extension CGSize {
    var aspectRatio: CGFloat {
        width / height
    }
    
    func scaled(by factor: CGFloat) -> CGSize {
        CGSize(width: width * factor, height: height * factor)
    }
}
