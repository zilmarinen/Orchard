//
//  NSMenu.swift
//  Base
//
//  Created by Zack Brown on 12/11/2026.
//

import AppKit

extension NSMenu {
    
    public enum MenuType: Identifiable {
        
        case editorSettings
        
        public var id: String {
            
            switch self {
                
            case .editorSettings: "Editor Settings"
            }
        }
    }
    
    public convenience init(type: MenuType) {
        
        self.init(title: type.id)
    }
}
