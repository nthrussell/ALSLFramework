//
//  JSONDecoder+Extension.swift
//  ALSLFramework
//
//  Created by Minhajul Arafin Russel on 6/8/25.
//

import Foundation

extension JSONDecoder {
    func decode<T: Decodable>(from data: Data) throws -> T {
        do {
            return try self.decode(T.self, from: data)
        } catch DecodingError.dataCorrupted {
            throw APIError.corruptedData
        } catch let DecodingError.keyNotFound(key, context) {
            Logger.log("Key:\(key), not found", context.debugDescription)
            throw APIError.keyNotFound
        } catch let DecodingError.typeMismatch(type, context) {
            Logger.log("type:\(type), missmatch", context.debugDescription)
            throw APIError.typeMissMatch
        } catch let DecodingError.valueNotFound(type, context) {
            Logger.log("value:\(type) not found:", context.debugDescription)
            throw APIError.valueNotFound
        } catch {
            throw APIError.decoding
        }
    }
}
