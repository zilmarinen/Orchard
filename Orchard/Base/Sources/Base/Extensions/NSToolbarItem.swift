//
//  NSToolbarItem.swift
//
//  Created by Zack Brown on 11/07/2025.
//

import AppKit

extension NSToolbarItem {
    
    public convenience init(item: Item) {
        
        self.init(itemIdentifier: item.identifier)
        
        label = item.id
        title = item.title
        toolTip = item.title
        paletteLabel = item.title
        image = item.image
        isNavigational = item.isNavigational
        isBordered = true
    }
    
    public enum Item: String,
                      Identifiable {
        
        case chevronBackward
        
        case editorSettings
        
        public var id: String { rawValue }
        
        public var isNavigational: Bool { self == .chevronBackward }
        
        public var identifier: NSToolbarItem.Identifier {
            
            switch self {
                
            case .chevronBackward: .chevronBackward
            
            case .editorSettings: .editorSettings
            }
        }
        
        internal var image: NSImage? {
            
            switch self {
                
            case .chevronBackward: .init(icon: .chevronBackward)
                
            case .editorSettings: .init(icon: .slider)
            }
        }
        
        internal var title: String {
            
            ""
        }
    }
}

extension NSToolbarItem.Identifier {
    
    public static let chevronBackward = NSToolbarItem.Identifier("chevronBackward")
    public static let editorSettings = NSToolbarItem.Identifier("editorSettings")
}
