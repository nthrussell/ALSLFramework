//
//  APIError.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 6/8/25.
//

enum APIError: Error {
    case networkError(Error)
    case invalidURL
    case invalidResponse
    case decoding
    case corruptedData
    case keyNotFound
    case typeMissMatch
    case valueNotFound
    case statusCode(Int)
}
