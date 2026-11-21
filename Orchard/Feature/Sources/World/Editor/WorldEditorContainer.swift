//
//  WorldEditorContainer.swift
//
//  Created by Zack Brown on 10/07/2025.
//

import Alluvium
import AppKit
import Base
import Container
import Deltille
import Design
import Harvest

internal protocol WorldEditorContainerDelegate: AnyObject {
    
    func worldEditorContainer(_ container: WorldEditorContainer,
                              didSelect selection: Document.Selection)
}

internal class WorldEditorContainer: ContainerViewController,
                                     NSMenuDelegate {
    
    internal lazy var settingsToolbarItem = with(NSMenuToolbarItem(item: .editorSettings)) {
        
        $0.showsIndicator = true
        $0.menu = settingsMenu
        $0.target = self
        $0.action = #selector(menuItem(_:))
    }
    
    private lazy var settingsMenu = with(NSMenu(type: .editorSettings)) {
        
        $0.delegate = self
        $0.addItem(showGridMenuItem)
        $0.addItem(.separator())
        $0.addItem(zoomLevel1MenuItem)
        $0.addItem(zoomLevel2MenuItem)
        $0.addItem(zoomLevel4MenuItem)
    }
    
    private lazy var showGridMenuItem = NSMenuItem(type: .toggleGrid,
                                                   target: self,
                                                   action: #selector(menuItem(_:)))
    
    private lazy var zoomLevel1MenuItem = with(NSMenuItem(type: .zoomLevel,
                                                          target: self,
                                                          action: #selector(menuItem(_:)))) {
        
        $0.title = "1x"
    }
    
    private lazy var zoomLevel2MenuItem = with(NSMenuItem(type: .zoomLevel,
                                                          target: self,
                                                          action: #selector(menuItem(_:)))) {
        
        $0.title = "2x"
    }
    
    private lazy var zoomLevel4MenuItem = with(NSMenuItem(type: .zoomLevel,
                                                          target: self,
                                                          action: #selector(menuItem(_:)))) {
        
        $0.title = "4x"
    }
    
    private lazy var editorController = EditorViewController(dataSource: self,
                                                             delegate: self)
    
    private let viewModel: WorldViewModel
    private weak var delegate: WorldEditorContainerDelegate?
    
    internal init(viewModel: WorldViewModel,
                  delegate: WorldEditorContainerDelegate) {
        
        self.viewModel = viewModel
        self.delegate = delegate
        
        super.init()
        
        set(content: editorController)
    }
    
    @available(*, unavailable)
    required public init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    internal override func viewDidLoad() {
        
        super.viewDidLoad()
        
        reload()
    }
    
    internal func reload() {
     
        viewModel.load()
        
        focus()
    }
    
    internal func focus() {
     
        //
    }
}

private extension WorldEditorContainer {
    
    @objc
    func menuItem(_ sender: NSMenuItem) {
        
        switch sender {
            
        case settingsToolbarItem:
            
            editorController.update(showGrid: !editorController.showGrid)
            
        case showGridMenuItem:
            
            editorController.update(showGrid: !editorController.showGrid)
            
        case zoomLevel1MenuItem:
            
            editorController.update(zoomLevel: .x1)
            
        case zoomLevel2MenuItem:
            
            editorController.update(zoomLevel: .x2)
            
        case zoomLevel4MenuItem:
            
            editorController.update(zoomLevel: .x4)
            
        default: fatalError("Invalid sender for menu item")
        }
    }
}

internal extension WorldEditorContainer {
 
    func menu(_ menu: NSMenu,
              update item: NSMenuItem,
              at index: Int,
              shouldCancel: Bool) -> Bool {
        
        switch item {
            
        case showGridMenuItem:
            
            showGridMenuItem.state = editorController.showGrid ? .on : .off
            
        case zoomLevel1MenuItem:
            
            zoomLevel1MenuItem.state = editorController.zoomLevel == .x1 ? .on : .off
            
        case zoomLevel2MenuItem:
            
            zoomLevel2MenuItem.state = editorController.zoomLevel == .x2 ? .on : .off
            
        case zoomLevel4MenuItem:
            
            zoomLevel4MenuItem.state = editorController.zoomLevel == .x4 ? .on : .off
            
        default: break
        }
        
        return true
    }
    
    func numberOfItems(in menu: NSMenu) -> Int {
        
        settingsMenu.numberOfItems
    }
}

extension WorldEditorContainer: EditorViewDataSource {}

extension WorldEditorContainer: EditorViewDelegate {}
