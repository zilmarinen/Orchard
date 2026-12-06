//
//  FileWrapper.swift
//
//  Created by Zack Brown on 14/07/2025.
//

import Deltille
import Foundation

extension FileWrapper {
    
    enum Key {
        
        case region(triangle: Triangle)
        case regions
        case zone(triangle: Triangle)
        case zones
        
        case world
        
        internal var path: String {
            
            guard let suffix else { return filename }
            
            return filename + "." + suffix
        }
        
        private var filename: String {
            
            switch self {
                
            case let .region(triangle): triangle.id
            case .regions: "regions"
            case .world: "world"
            case let .zone(triangle): triangle.id
            case .zones: "zones"
            }
        }
        
        private var suffix: String? {
            
            switch self {
                
            case .region,
                 .world,
                 .zone: "json"
                
            default: nil
            }
        }
    }
    
    func fileWrapper(forKey key: Key) -> FileWrapper? {
        
        fileWrappers?[key.path]
    }
    
    func regularFileContents(forKey key: Key) -> Data? {
        
        fileWrapper(forKey: key)?.regularFileContents
    }
}

extension [String: FileWrapper] {
    
    mutating func write(value: FileWrapper,
                        forKey key: FileWrapper.Key) {
        
        self[key.path] = value
    }
}
