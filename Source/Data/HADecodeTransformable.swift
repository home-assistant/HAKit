import Foundation

/// Decode a value by massagging into another type
///
/// For example, this allows decoding a Date from a String without having to do intermediate casting in calling code.
public protocol HADecodeTransformable {
    /// Convert some value to the expected value
    /// - Parameter value: The value to decode
    /// - Throws: If the value contained errors preventing transform
    /// - Returns: An instance from value -- nil allowed
    static func decode(unknown value: Any) throws -> Self?
}

// MARK: - Containers

extension Optional: HADecodeTransformable where Wrapped: HADecodeTransformable {
    /// Transforms any transformable item into an Optional version
    /// - Parameter value: The value to be converted
    /// - Throws: If the underlying decode throws
    /// - Returns: An Optional-wrapped transformed value
    public static func decode(unknown value: Any) throws -> Self? {
        try Wrapped.decode(unknown: value)
    }
}

extension Array: HADecodeTransformable where Element: HADecodeTransformable {
    /// Transforms any array of transformable items
    /// - Parameter value: The array of values to convert
    /// - Throws: If the underlying decode throws
    /// - Returns: The array of values converted, compacted to remove any failures
    public static func decode(unknown value: Any) throws -> Self? {
        guard let value = value as? [Any] else { return nil }

        if let lossyType = Element.self as? HALossyArrayElementDecodable.Type {
            return value.compactMap { lossyType.decodeIgnoringFailure(data: .init(value: $0)) as? Element }
        }

        return try value.compactMap { try Element.decode(unknown: $0) }
    }
}

extension Dictionary: HADecodeTransformable where Key == String, Value: HADecodeTransformable {
    /// Transforms a dictionary whose values are transformable items
    /// - Parameter value: The dictionary with values to be transformed
    /// - Throws: If the underlying decode throws
    /// - Returns: The dictionary of values converted, compacted to remove any failures
    public static func decode(unknown value: Any) throws -> Self? {
        guard let value = value as? [String: Any] else { return nil }
        return try value.compactMapValues { try Value.decode(unknown: $0) }
    }
}

// MARK: - Values

extension HAData: HADecodeTransformable {
    /// Allows HAData to be transformed from any underlying value
    /// - Parameter value: Any value
    /// - Returns: The `HAData`-wrapped version of the value
    public static func decode(unknown value: Any) -> Self? {
        Self(value: value)
    }
}

extension Date: HADecodeTransformable {
    /// Date formatters
    private static let formatters: [ISO8601DateFormatter] = [
        {
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withFractionalSeconds, .withInternetDateTime]
            return formatter
        }(),
        {
            let formatter = ISO8601DateFormatter()
            // if python has `0` as the milliseconds value, it omits the field entirely
            formatter.formatOptions = [.withInternetDateTime]
            return formatter
        }(),
    ]

    @available(iOS 15, macOS 12, tvOS 15, watchOS 8, *)
    internal static func parseISO8601(_ value: String) -> Date? {
        guard let dot = value.firstIndex(of: ".") else {
            return try? ISO8601FormatStyle().parse(value)
        }

        // Home Assistant sends microseconds. Match ISO8601DateFormatter's truncation to
        // milliseconds, since HAEntity compares lastUpdated for exact equality.
        let fraction = value[value.index(after: dot)...].prefix(while: \.isNumber)
        var timestamp = value
        if fraction.count > 3 {
            timestamp.removeSubrange(fraction.dropFirst(3).startIndex ..< fraction.endIndex)
        }
        guard let date = try? ISO8601FormatStyle(includingFractionalSeconds: true).parse(timestamp) else {
            return nil
        }
        // Rebuild from Unix milliseconds to avoid sub-microsecond floating-point differences.
        return Date(timeIntervalSince1970: (date.timeIntervalSince1970 * 1000).rounded() / 1000)
    }

    internal static func parseLegacyISO8601(_ value: String) -> Date? {
        for formatter in formatters {
            if let date = formatter.date(from: value) {
                return date
            }
        }
        return nil
    }

    /// Converts from ISO 8601 (with or without milliseconds) String to Date
    /// - Parameter value: A string value to convert
    /// - Returns: The value converted to a Date, or nil if not possible
    public static func decode(unknown value: Any) -> Self? {
        if let timestamp = value as? Double {
            return Date(timeIntervalSince1970: timestamp)
        }

        if let value = value as? String {
            if #available(iOS 15, macOS 12, tvOS 15, watchOS 8, *), let date = parseISO8601(value) {
                return date
            }
            return parseLegacyISO8601(value)
        }

        return nil
    }
}

public extension HADecodeTransformable where Self: RawRepresentable {
    /// Converts from an unknown value to this raw representable type
    /// - Parameter value: The value to attempt to convert
    /// - Returns: The value transformed, if it is of the right type and init succeeds
    static func decode(unknown value: Any) -> Self? {
        guard let value = value as? RawValue else { return nil }
        return Self(rawValue: value)
    }
}
