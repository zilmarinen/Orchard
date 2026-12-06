//
//  NSMenu.swift
//  Base
//
//  Created by Zack Brown on 12/11/2026.
//

import AppKit

extension NSMenu {
    
    public enum MenuType: Identifiable {
        
        case editRegion
        case editZone
        
        public var id: String {
            
            switch self {
                
            case .editRegion: "Region"
            case .editZone: "Zone"
            }
        }
    }
    
    public convenience init(type: MenuType) {
        
        self.init(title: type.id)
    }
}
