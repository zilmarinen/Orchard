//
//  Toolbar.swift
//
//  Created by Zack Brown on 11/07/2025.
//

import Alluvium
import AppKit

public protocol ToolbarDelegate: AnyObject {
    
    func toolbar(_ toolbar: Toolbar,
                 didTap item: NSToolbarItem.Item)
    
    func toolbar(_ toolbar: Toolbar,
                 itemFor item: NSToolbarItem.Item) -> NSToolbarItem?
    
    func toolbar(defaultItemIdentifiers toolbar: Toolbar) -> [NSToolbarItem.Identifier]
}

public extension ToolbarDelegate {
    
    func toolbar(_ toolbar: Toolbar,
                 didTap item: NSToolbarItem.Item) {}
}

@MainActor
public class Toolbar: NSToolbar,
                      NSToolbarDelegate {
    
    private lazy var back = with(NSToolbarItem(item: .chevronBackward)) {
        
        $0.target = self
        $0.action = #selector(toolbarItem(_:))
    }
    
    private lazy var editorSettings = with(NSMenuToolbarItem(item: .editorSettings)) {
        
        $0.showsIndicator = false
    }
    
    private weak var eventHandler: ToolbarDelegate?
    
    public init(eventHandler: ToolbarDelegate) {
        
        self.eventHandler = eventHandler
        
        super.init(identifier: "orchard.toolbar")
        
        allowsDisplayModeCustomization = false
        allowsExtensionItems = false
        allowsUserCustomization = false
        delegate = self
        displayMode = .iconOnly
    }
}

extension Toolbar {
 
    @objc
    private func toolbarItem(_ sender: NSToolbarItem) {
        
        guard let item = NSToolbarItem.Item(rawValue: sender.label) else { return }
        
        eventHandler?.toolbar(self,
                              didTap: item)
        
        selectedItemIdentifier = nil
    }
}

extension Toolbar {
    
    public func toolbar(_ toolbar: NSToolbar,
                        itemForItemIdentifier itemIdentifier: NSToolbarItem.Identifier,
                        willBeInsertedIntoToolbar flag: Bool) -> NSToolbarItem? {
        
        guard let item = NSToolbarItem.Item(rawValue: itemIdentifier.rawValue) else { return nil }
        
        return eventHandler?.toolbar(self,
                                     itemFor: item)
    }
    
    public func toolbarDefaultItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] {
        
        eventHandler?.toolbar(defaultItemIdentifiers: self) ?? []
    }
    
    public func toolbarAllowedItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] {
        
        toolbarDefaultItemIdentifiers(toolbar)
    }
    
    public func toolbarSelectableItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] {
        
        []
    }
}
