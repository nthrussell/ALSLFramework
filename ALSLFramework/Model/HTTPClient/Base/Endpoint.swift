//
//  Endpoint.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 6/8/25.
//

protocol Endpoint {
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: Any]? { get }
    var parameters: [String: Any]? { get }
    var body: [String: Any]? { get }
}
