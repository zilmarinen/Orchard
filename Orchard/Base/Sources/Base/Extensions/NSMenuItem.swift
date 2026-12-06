//
//  NSMenuItem.swift
//  Base
//
//  Created by Zack Brown on 12/11/2026.
//

import AppKit

extension NSMenuItem {
    
    public enum ItemType: Identifiable {
        
        case deleteRegion
        case deleteZone
        
        case focusRegion
        case focusZone
        
        public var id: String {
            
            switch self {
                
            case .deleteRegion: "Delete Region"
            case .deleteZone: "Delete Zone"
                
            case .focusRegion: "Focus Region"
            case .focusZone: "Focus Zone"
            }
        }
    }
    
    public convenience init(type: ItemType,
                            target: AnyObject? = nil,
                            action: Selector? = nil) {
        
        self.init(title: type.id,
                  action: action,
                  keyEquivalent: "")
        
        self.target = target
        self.toolTip = type.id
    }
}
