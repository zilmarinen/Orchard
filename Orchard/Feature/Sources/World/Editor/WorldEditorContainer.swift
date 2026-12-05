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

internal class WorldEditorContainer: NSViewController,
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
        
        $0.title = "x1"
        $0.keyEquivalent = "1"
        $0.keyEquivalentModifierMask = .numericPad
    }
    
    private lazy var zoomLevel2MenuItem = with(NSMenuItem(type: .zoomLevel,
                                                          target: self,
                                                          action: #selector(menuItem(_:)))) {
        
        $0.title = "x2"
        $0.keyEquivalent = "2"
        $0.keyEquivalentModifierMask = .numericPad
    }
    
    private lazy var zoomLevel4MenuItem = with(NSMenuItem(type: .zoomLevel,
                                                          target: self,
                                                          action: #selector(menuItem(_:)))) {
        
        $0.title = "x4"
        $0.keyEquivalent = "3"
        $0.keyEquivalentModifierMask = .numericPad
    }
    
    private lazy var editorView = with(EditorView(.x2,
                                                  dataSource: self)) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
    }
    
    private let viewModel: WorldViewModel
    private weak var delegate: WorldEditorContainerDelegate?
    
    internal init(viewModel: WorldViewModel,
                  delegate: WorldEditorContainerDelegate) {
        
        self.viewModel = viewModel
        self.delegate = delegate
        
        super.init(nibName: nil,
                   bundle: nil)
    }
    
    @available(*, unavailable)
    required public init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    internal override func viewDidLoad() {
        
        super.viewDidLoad()
        
        view.addSubview(editorView)
        
        NSLayoutConstraint.activate([
                    
            editorView.topAnchor.constraint(equalTo: view.topAnchor),
            editorView.leftAnchor.constraint(equalTo: view.leftAnchor),
            editorView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            editorView.rightAnchor.constraint(equalTo: view.rightAnchor)
        ])
        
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
            
        case settingsToolbarItem,
             showGridMenuItem:
            
            editorView.drawGrid = !editorView.drawGrid
            
        case zoomLevel1MenuItem:
            
            editorView.lattice = .x1
            
        case zoomLevel2MenuItem:
            
            editorView.lattice = .x2
            
        case zoomLevel4MenuItem:
            
            editorView.lattice = .x4
            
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
            
            showGridMenuItem.state = editorView.drawGrid ? .on : .off
            
        case zoomLevel1MenuItem:
            
            zoomLevel1MenuItem.state = editorView.lattice == .x1 ? .on : .off
            
        case zoomLevel2MenuItem:
            
            zoomLevel2MenuItem.state = editorView.lattice == .x2 ? .on : .off
            
        case zoomLevel4MenuItem:
            
            zoomLevel4MenuItem.state = editorView.lattice == .x4 ? .on : .off
            
        default: break
        }
        
        return true
    }
    
    func numberOfItems(in menu: NSMenu) -> Int {
        
        settingsMenu.numberOfItems
    }
}

extension WorldEditorContainer: EditorViewDataSource {
    
    
}
