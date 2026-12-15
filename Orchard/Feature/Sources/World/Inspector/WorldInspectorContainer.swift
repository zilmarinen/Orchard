//
//  WorldInspectorContainer.swift
//
//  Created by Zack Brown on 12/07/2025.
//

import AppKit
import Base
import Container
import Design

internal protocol WorldInspectorContainerDelegate: NSViewController {
    
    func worldInspectorContainer(_ container: WorldInspectorContainer,
                                 didRequestDeletionFor selection: Document.Selection)
    
    func worldInspectorContainer(_ container: WorldInspectorContainer,
                                 didRequestEditingFor selection: Document.Selection)
    
    func worldInspectorContainer(_ container: WorldInspectorContainer,
                                 didUpdate selection: Document.Selection)
}

internal class WorldInspectorContainer: ContainerViewController {
    
    private let emptyViewController = EmptyViewController.noSelection
    
    private let viewModel: ViewModel
    private weak var delegate: WorldInspectorContainerDelegate?
    
    internal init(viewModel: ViewModel,
                  delegate: WorldInspectorContainerDelegate) {
        
        self.viewModel = viewModel
        self.delegate = delegate
        
        super.init()
    }
    
    override internal func viewDidLoad() {
        
        super.viewDidLoad()
        
        reload()
    }
    
    internal func reload() {
        
        switch viewModel.selection {
            
        case .none:
            
            set(content: emptyViewController)
            
        case .region:
            
            set(content: NSViewController())
            
        case .zone:
            
            set(content: emptyViewController)
        }
    }
}
