//
//  WorldEditorContainer.swift
//
//  Created by Zack Brown on 10/07/2025.
//

import AppKit
import Base
import Container
import Deltille
import Design
import Trellis

internal protocol WorldEditorContainerDelegate: NSViewController {
    
    func worldEditorContainer(_ container: WorldEditorContainer,
                              didSelect selection: Document.Selection)
}

internal class WorldEditorContainer: ContainerViewController {
    
    private lazy var sceneController = SceneViewController(viewModel.document.undoManager)
    
    private let viewModel: ViewModel
    private weak var delegate: WorldEditorContainerDelegate?
    
    internal init(viewModel: ViewModel,
                  delegate: WorldEditorContainerDelegate) {
        
        self.viewModel = viewModel
        self.delegate = delegate
        
        super.init()
        
        set(content: sceneController)
    }
    
    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        
        fatalError("init(coder:) has not been implemented")
    }
    
    internal func reload() {
        
        //editorContainer.reload()
    }
    
    internal func focus() {
        
        /*switch viewModel.selection {
            
        case .region(let triangle):
            
            editorContainer.focus(triangle,
                                  .region)
            
        case .none: break
            
        default: fatalError("Invalid selection")
        }*/
    }
}
