//
//  NSMenu.swift
//  Base
//
//  Created by Zack Brown on 12/11/2026.
//

import AppKit

public extension NSMenu {
    
    enum MenuType: Identifiable {
        
        case editRegion
        case editZone
        
        case tools
        
        public var id: String {
            
            switch self {
                
            case .editRegion: "Region"
                
            case .editZone: "Zone"
                
            case .tools: "Tools"
            }
        }
    }
    
    convenience init(type: MenuType) {
        
        self.init(title: type.id)
    }
}
