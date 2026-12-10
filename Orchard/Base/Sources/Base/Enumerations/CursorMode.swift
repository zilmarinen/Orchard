//
//  CursorMode.swift
//  Base
//
//  Created by Zack Brown on 10/12/2026.
//

public enum CursorMode: Identifiable {
    
    case tile
    case vertex
    
    public var id: String {
        
        switch self {
            
        case .tile: "T"
        case .vertex: "V"
        }
    }
}
