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
    
    private lazy var sceneController = SceneViewController(self,
                                                           self)
    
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
        
        // editorContainer.reload()
    }
    
    internal func focus() {
        
        /* switch viewModel.selection {
         
         case .region(let triangle):
         
             editorContainer.focus(triangle,
                                   .region)
         
         case .none: break
         
         default: fatalError("Invalid selection")
         } */
    }
}

extension WorldEditorContainer: @MainActor SceneViewControllerDataSource {
    
    func undoManager(for controller: SceneViewController) -> UndoManager? {
        
        viewModel.document.undoManager
    }
}

extension WorldEditorContainer: @MainActor SceneViewControllerDelegate {
    
    internal func sceneViewController(didApplyCommand controller: SceneViewController) {
        
        print("DidApply")
        
        viewModel.document.updateChangeCount(.changeDone)
    }
    
    internal func sceneViewController(didUndoCommand controller: SceneViewController) {
        
        print("DidUndo")
        
        viewModel.document.updateChangeCount(.changeUndone)
    }
}
