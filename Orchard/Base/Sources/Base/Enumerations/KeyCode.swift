//
//  KeyCode.swift
//  Base
//
//  Created by Zack Brown on 09/12/2026.
//

public enum KeyCode: UInt16, CaseIterable, Identifiable {
    
    case zero = 29
    case one = 18
    case two = 19
    case three = 20
    
    public var id: String {
        
        switch self {
            
        case .zero: "0"
        case .one: "1"
        case .two: "2"
        case .three: "3"
        }
    }
}
