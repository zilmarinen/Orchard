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
        
        $0.showsIndicator = false
        $0.menu = settingsMenu
    }
    
    private lazy var settingsMenu = with(NSMenu(type: .editorSettings)) {
        
        $0.delegate = self
        $0.addItem(showGridMenuItem)
        $0.addItem(.separator())
        $0.addItem(zoomMenuItem)
    }
    
    private lazy var showGridMenuItem = NSMenuItem(type: .toggleGrid,
                                                   target: self,
                                                   action: #selector(menuItem(_:)))
    
    private lazy var zoomMenuItem = with(NSMenuItem(type: .toggleGrid,
                                                    target: self,
                                                    action: #selector(menuItem(_:)))) {
        
        $0.view = zoomStepper
    }
    
    private lazy var zoomStepper = with(StepperControl(title: "Zoom",
                                                       value: 0)) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.increment = 10
        $0.valueDidChange = { [weak self] value in
        
            guard let self else { return }
            
            self.editorController.update(lattice: Double(value))
        }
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
            
        case showGridMenuItem:
            
            editorController.update(showGrid: !editorController.showGrid)
            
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
