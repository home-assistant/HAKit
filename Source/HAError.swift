import Foundation

/// Overall error wrapper for the library
public enum HAError: Error, Equatable, LocalizedError {
    /// An error occurred in parsing or other internal handling
    case `internal`(debugDescription: String)
    /// An underlying error occurred, in e.g. Codable parsing or otherwise. NSError because Equatable is annoying.
    case underlying(NSError)
    /// An error response from the server indicating a request problem
    case external(ExternalError)

    /// A description of the error, see `LocalizedError` or access via `localizedDescription`
    public var errorDescription: String? {
        switch self {
        case let .external(error): return error.message
        case let .underlying(error): return error.localizedDescription
        case let .internal(debugDescription): return debugDescription
        }
    }

    /// Description of a server-delivered error
    public struct ExternalError: Equatable {
        /// The code provided with the error
        public var code: String
        /// The message provided with the error
        public var message: String
        /// The integration whose translations have a sentence for the error, if it has one
        public var translationDomain: String?
        /// The key of that sentence, under the `exceptions` of the integration's translations
        public var translationKey: String?
        /// What fills in the placeholders of that sentence
        public var translationPlaceholders: [String: String]

        /// Error produced via a malformed response; rare.
        public static var invalid: ExternalError {
            .init(invalid: ())
        }

        init(_ errorValue: Any?) {
            // Not all of it is text: the placeholders of a translated error are a dictionary.
            if let error = errorValue as? [String: Any],
               let code = error["code"] as? String,
               let message = error["message"] as? String {
                self.init(
                    code: code,
                    message: message,
                    translationDomain: error["translation_domain"] as? String,
                    translationKey: error["translation_key"] as? String,
                    translationPlaceholders: (error["translation_placeholders"] as? [String: Any] ?? [:])
                        .compactMapValues { value in
                            (value as? String) ?? (value as? NSNumber)?.stringValue
                        }
                )
            } else {
                self.init(invalid: ())
            }
        }

        /// Construct an external error
        ///
        /// Likely just useful for writing unit tests or other constructed situations.
        ///
        /// - Parameters:
        ///   - code: The error code
        ///   - message: The message
        ///   - translationDomain: The integration whose translations have a sentence for the error
        ///   - translationKey: The key of that sentence
        ///   - translationPlaceholders: What fills in the placeholders of that sentence
        public init(
            code: String,
            message: String,
            translationDomain: String? = nil,
            translationKey: String? = nil,
            translationPlaceholders: [String: String] = [:]
        ) {
            self.code = code
            self.message = message
            self.translationDomain = translationDomain
            self.translationKey = translationKey
            self.translationPlaceholders = translationPlaceholders
        }

        private init(invalid: ()) {
            self.init(code: "invalid_error_response", message: "unable to parse error response")
        }
    }
}
