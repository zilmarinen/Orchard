//
//  Tool.swift
//  Base
//
//  Created by Zack Brown on 12/12/2026.
//

import AppKit

public enum Tool: CaseIterable, Identifiable {
    
    case foliage
    
    case surface
    
    case water
    
    public var id: String {
        
        switch self {
            
        case .foliage: "Foliage"
        case .surface: "Surface"
        case .water: "Water"
        }
    }
    
    public var color: NSColor {
        
        switch self {
            
        case .foliage: .systemGreen
        
        case .surface: .systemBrown
        
        case .water: .systemBlue
        }
    }
    
    public var image: NSImage? {
        
        switch self {
            
        case .foliage: .init(icon: .tree)
        
        case .surface: .init(icon: .mountain)
        
        case .water: .init(icon: .waves)
        }
    }
}
