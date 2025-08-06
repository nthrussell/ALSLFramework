//
//  RequestBuilder.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 6/8/25.
//

import Foundation

class RequestBuilder {
    func makeRequest(from endpoint: Endpoint) throws -> URLRequest {
        let url = try makeURL(from: endpoint)
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.addValue("application/json", forHTTPHeaderField: "Content-type")
        
        if let headers = endpoint.headers {
            for (key, value) in headers {
                request.addValue("\(value)", forHTTPHeaderField: key)
            }
        }
        
        if let body = endpoint.body {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        }
        
        return request
    }
    
    func makeURL(from endpoint: Endpoint) throws -> URL {
        var components = URLComponents()
        components.scheme = "https"
        components.host = Constants.URL.baseURL
        components.path = Constants.URL.version + endpoint.path
        
        if let params = endpoint.parameters {
            components.queryItems = params.compactMap { key, value in
                return URLQueryItem(name: key, value: "\(value)")
            }
        }
        
        guard let url = components.url else {
            throw APIError.invalidURL
        }
        
        return url
    }
}

