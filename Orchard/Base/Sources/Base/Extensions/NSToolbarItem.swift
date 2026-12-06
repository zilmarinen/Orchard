//
//  NSToolbarItem.swift
//
//  Created by Zack Brown on 11/07/2025.
//

import AppKit

public extension NSToolbarItem {
    
    convenience init(item: Item) {
        
        self.init(itemIdentifier: item.identifier)
        
        label = item.id
        title = item.title
        toolTip = item.title
        paletteLabel = item.title
        image = item.image
        isNavigational = item.isNavigational
        isBordered = true
    }
    
    enum Item: String,
        Identifiable {
        
        case chevronBackward
        
        public var id: String { rawValue }
        
        public var isNavigational: Bool { self == .chevronBackward }
        
        public var identifier: NSToolbarItem.Identifier {
            
            switch self {
                
            case .chevronBackward: .chevronBackward
            }
        }
        
        internal var image: NSImage? {
            
            switch self {
                
            case .chevronBackward: .init(icon: .chevronBackward)
            }
        }
        
        internal var title: String {
            
            ""
        }
    }
}

public extension NSToolbarItem.Identifier {
    
    static let chevronBackward = NSToolbarItem.Identifier("chevronBackward")
}
