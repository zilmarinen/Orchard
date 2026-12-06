//
//  NSAlert.swift
//
//  Created by Zack Brown on 05/08/2025.
//

import AppKit

public extension NSAlert {
    
    enum AlertType {
        
        case deleteRegion(identifier: String)
        case deleteZone(identifier: String)
        
        public var message: String {
            
            switch self {
                
            case let .deleteRegion(identifier): "Do you want Delete Region \"\(identifier)\"?"
            case let .deleteZone(identifier): "Do you want Delete Zone \"\(identifier)\"?"
            }
        }
        
        public var information: String {
            
            switch self {
                
            case .deleteRegion,
                 .deleteZone: "This operation cannot be undone."
            }
        }
    }
    
    convenience init(type: AlertType,
                     style: NSAlert.Style = .warning,
                     buttons: [NSAlert.Button]) {
        
        self.init()
        
        messageText = type.message
        informativeText = type.information
        alertStyle = style
        
        buttons.forEach { addButton(withTitle: $0.id) }
    }
}

public extension NSAlert {
    
    enum Button: String,
        Identifiable {
        
        case cancel
        case delete
        case deleteRegion = "Delete Region"
        case deleteZone = "Delete Zone"
        
        public var id: String { rawValue.capitalized }
    }
}
