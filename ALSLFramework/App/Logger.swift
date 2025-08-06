//
//  Logger.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 6/8/25.
//

import Foundation

final class Logger {
    static func log(_ text: String) {
    #if DEBUG
        print(text)
    #endif
    }
    
    static func log(_ objects: Any...) {
    #if DEBUG
        objects.forEach({ print($0) })
    #endif
    }
    
    static func logRequest(with request: URLRequest, for prefix: String = "") {
    #if DEBUG
        print("\nMaking Request for \(prefix):\n")
        print("URL: \(request.url?.absoluteString ?? "")")
        print("Method: \(request.httpMethod ?? "")")
        print("Headers: \(request.allHTTPHeaderFields ?? [:])")
        print("Query: \(request.url?.query() ?? "")")
        print("Body: \(request.httpBody ?? Data())")

        if let body = request.httpBody, let bodyString = String(data: body, encoding: .utf8) {
            print("Request Body: \(bodyString)")
        }
        print("REQUEST ENDS ============================== *** \n")
    #endif
    }
    
    static func logJSON(from data: Data, prefix: String = "") {
    #if DEBUG
        do {
            let jsonObject = try JSONSerialization.jsonObject(with: data, options: [])
            let prettyJSONData = try JSONSerialization.data(withJSONObject: jsonObject, options: .prettyPrinted)
            if let prettyJSONString = String(data: prettyJSONData, encoding: .utf8) {
                print("\(prefix) JSON Response:")
                var stringValue: String
                stringValue = prettyJSONString
                    .replacingOccurrences(of: "\\/", with: "/")  // Fix URLs
                    .replacingOccurrences(of: "\\n", with: "\n") // Handle newlines
                    .replacingOccurrences(of: "\\\"", with: "\"") // Handle quotes
                
                print(stringValue)
                print("RESPONSE ENDS ============================== *** \n")
            }
        } catch {
            print("\(prefix) Failed to parse JSON: \(error)")
            if let string = String(data: data, encoding: .utf8) {
                print("\(prefix) Raw response:")
                print(string)
            }
        }
    #endif
    }
    
    static func logDecodedJSON<T>(from object: T, prefix: String = "") {
    #if DEBUG
        if let encodable = object as? any Encodable {
            // Use JSONEncoder for Encodable types
            do {
                let encoder = JSONEncoder()
                encoder.outputFormatting = .prettyPrinted
                let prettyJSONData = try encoder.encode(encodable)
                if let prettyJSONString = String(data: prettyJSONData, encoding: .utf8) {
                    print("\(prefix) DECODED JSON Response:")
                    let stringValue = prettyJSONString
                        .replacingOccurrences(of: "\\/", with: "/")
                        .replacingOccurrences(of: "\\n", with: "\n")
                        .replacingOccurrences(of: "\\\"", with: "\"")
                    print(stringValue)
                }
            } catch {
                print("\(prefix) Failed to encode object: \(error)")
                print(object)
            }
        } else {
            // Fallback for non-Encodable types
            print("\(prefix) Decoded Object (not Encodable):")
            print(object)
        }
        print("DECODED JSON RESPONSE ENDS ============================== *** \n")
    #endif
    }
    
    private init() { }
}
