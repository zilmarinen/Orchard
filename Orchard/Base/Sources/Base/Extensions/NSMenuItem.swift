//
//  NSMenuItem.swift
//  Base
//
//  Created by Zack Brown on 12/11/2026.
//

import AppKit

public extension NSMenuItem {
    
    enum ItemType: Identifiable {
        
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
    
    convenience init(type: ItemType,
                     target: AnyObject? = nil,
                     action: Selector? = nil) {
        
        self.init(title: type.id,
                  action: action,
                  keyEquivalent: "")
        
        self.target = target
        self.toolTip = type.id
    }
    
    convenience init(tool: Tool,
                     target: AnyObject? = nil,
                     action: Selector? = nil) {
        
        self.init(title: tool.id,
                  action: action,
                  keyEquivalent: "")
        
        self.target = target
        self.toolTip = tool.id
        self.image = tool.image
        self.preferredImageVisibility = .visible
        self.representedObject = tool
    }
}
