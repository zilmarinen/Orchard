//
//  NSMenuItem.swift
//  Base
//
//  Created by Zack Brown on 12/11/2026.
//

import AppKit

extension NSMenuItem {
    
    public enum ItemType: Identifiable {
        
        case toggleGrid
        
        case zoomLevel
        
        public var id: String {
            
            switch self {
                
            case .toggleGrid: "Show Grid"
                
            case .zoomLevel: "Zoom Level"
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
