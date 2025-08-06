//
//  HTTPClient.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 6/8/25.
//

import Foundation

class HTTPClient {
    private let requestbuilder: RequestBuilder
    private let download: HTTPDataDownloader
    
    private lazy var decoder: JSONDecoder = {
        let aDecoder = JSONDecoder()
        return aDecoder
    }()
    
    init(requestbuilder: RequestBuilder = .init(), download: HTTPDataDownloader = URLSession.shared) {
        self.requestbuilder = requestbuilder
        self.download = download
    }
}

extension HTTPClient {
    func request(with endpoint: Endpoint) async throws -> Data {
        let request = try requestbuilder.makeRequest(from: endpoint)
        let data = try await download.httpData(for: request)
        
        return data
    }
    
    func request<T: Decodable>(with endpoint: Endpoint) async throws -> T {
        let request = try requestbuilder.makeRequest(from: endpoint)
        let data = try await download.httpData(for: request)
        
        //Logger.logRequest(with: request, for: "\(T.self)")
        //Logger.logJSON(from: data, prefix: "\(T.self)")

        let decodedData: T = try decoder.decode(from: data)
        //Logger.logDecodedJSON(from: decodedData, prefix: "\(T.self)")
        
        return decodedData
    }
}
