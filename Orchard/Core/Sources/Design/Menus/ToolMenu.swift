//
//  ToolMenu.swift
//  Core
//
//  Created by Zack Brown on 12/12/2026.
//

import AppKit
import Base

public protocol ToolMenuEventHandler: AnyObject {
    
    func toolMenu(_ menu: ToolMenu,
                  didSelect tool: Tool)
}

public class ToolMenu: NSMenu {
    
    private weak var eventHandler: ToolMenuEventHandler?
    
    public required init(_ selectedTool: Tool,
                         _ eventHandler: ToolMenuEventHandler) {
        
        self.eventHandler = eventHandler
        
        super.init(title: "Tools")
        
        addItem(.sectionHeader(title: title))
        
        for tool in Tool.allCases {
            
            guard tool != selectedTool else { continue }
            
            
            let item = NSMenuItem(tool: tool,
                                  target: self,
                                  action: #selector(menuItem(_:)))
            
            addItem(item)
        }
        
        addItem(.separator())
        addItem(.init(tool: selectedTool,
                      target: self,
                      action: #selector(menuItem(_:))))
    }
    
    @available(*, unavailable)
    required public init(coder: NSCoder) {
        
        fatalError("init(coder:) has not been implemented")
    }
}

internal extension ToolMenu {
    
    @objc
    func menuItem(_ sender: NSMenuItem) {
        
        guard let tool = sender.representedObject as? Tool else { return }
        
        eventHandler?.toolMenu(self,
                               didSelect: tool)
    }
}
