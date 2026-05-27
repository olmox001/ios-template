import Foundation

/// Network service protocol
protocol NetworkServiceProtocol {
    func request<T: Codable>(_ endpoint: Endpoint) async throws -> T
    func requestWithPagination<T: Codable>(_ endpoint: Endpoint) async throws -> PaginatedResponse<T>
}

/// API endpoint definition
protocol Endpoint {
    var baseURL: URL { get }
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String]? { get }
    var queryItems: [URLQueryItem]? { get }
    var body: Encodable? { get }
}

/// HTTP methods
enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
    case patch = "PATCH"
}

/// Comprehensive network service for API communication
final class NetworkService: NetworkServiceProtocol, @unchecked Sendable {
    static let shared = NetworkService()
    
    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder
    
    init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
        self.encoder = JSONEncoder()
        
        // Configure decoder
        let dateFormatter = ISO8601DateFormatter()
        self.decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let dateString = try container.decode(String.self)
            guard let date = dateFormatter.date(from: dateString) else {
                throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid date format")
            }
            return date
        }
    }
    
    func request<T: Codable>(_ endpoint: Endpoint) async throws -> T {
        let request = try buildURLRequest(from: endpoint)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        try validateStatusCode(httpResponse.statusCode)
        
        let decodedResponse = try decoder.decode(APIResponse<T>.self, from: data)
        
        guard decodedResponse.success, let result = decodedResponse.data else {
            throw NetworkError.serverError(decodedResponse.error ?? "Unknown error")
        }
        
        return result
    }
    
    func requestWithPagination<T: Codable>(_ endpoint: Endpoint) async throws -> PaginatedResponse<T> {
        let request = try buildURLRequest(from: endpoint)
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        try validateStatusCode(httpResponse.statusCode)
        return try decoder.decode(PaginatedResponse<T>.self, from: data)
    }
    
    private func buildURLRequest(from endpoint: Endpoint) throws -> URLRequest {
        var components = URLComponents(url: endpoint.baseURL.appendingPathComponent(endpoint.path), resolvingAgainstBaseURL: true)
        components?.queryItems = endpoint.queryItems
        
        guard let url = components?.url else {
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.allHTTPHeaderFields = endpoint.headers ?? [:]
        
        if let body = endpoint.body {
            request.httpBody = try encoder.encode(body)
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        
        return request
    }
    
    private func validateStatusCode(_ statusCode: Int) throws {
        switch statusCode {
        case 200...299:
            break
        case 400:
            throw NetworkError.badRequest
        case 401:
            throw NetworkError.unauthorized
        case 403:
            throw NetworkError.forbidden
        case 404:
            throw NetworkError.notFound
        case 500...599:
            throw NetworkError.serverError("Server error: \(statusCode)")
        default:
            throw NetworkError.unknownError(statusCode)
        }
    }
}

enum NetworkError: LocalizedError {
    case invalidURL
    case invalidResponse
    case badRequest
    case unauthorized
    case forbidden
    case notFound
    case serverError(String)
    case unknownError(Int)
    case decodingError(Error)
    case networkUnavailable
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid server response"
        case .badRequest:
            return "Bad request"
        case .unauthorized:
            return "Unauthorized"
        case .forbidden:
            return "Forbidden"
        case .notFound:
            return "Not found"
        case .serverError(let msg):
            return msg
        case .unknownError(let code):
            return "Unknown error: \(code)"
        case .decodingError(let error):
            return "Decoding error: \(error.localizedDescription)"
        case .networkUnavailable:
            return "Network unavailable"
        }
    }
}
