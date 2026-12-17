//
//  With.swift
//  Base
//
//  Created by Zack Brown on 16/12/2026.
//

import Foundation

@discardableResult
public func with<T>(_ value: T,
                    _ builder: (T) -> Void) -> T {
    
    builder(value)
    
    return value
}
