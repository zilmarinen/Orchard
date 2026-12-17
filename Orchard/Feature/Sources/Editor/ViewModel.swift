//
//  ViewModel.swift
//  Feature
//
//  Created by Zack Brown on 15/12/2026.
//

import Base
import Deltille
import Harvest
import Proscenium

@MainActor
internal class ViewModel {
    
    private(set) var focus: Triangle = .zero
    
    private(set) var zoomLevel: ZoomLevel = .x2
    
    internal lazy var scene = EditorScene(zoomLevel.lattice)
    internal lazy var manager = SceneManager(scene: scene,
                                             undoManager: document.undoManager,
                                             delegate: self)
    
    private(set) unowned(unsafe) var document: Document
    
    internal init(document: Document) {
        
        self.document = document
    }
}

internal extension ViewModel {
    
    // MARK: Focus
    
    func update(focus value: Triangle) {
        
        focus = value
    }
    
    // MARK: Zoom Level
    
    func update(zoomLevel value: ZoomLevel) {
        
        zoomLevel = value
        
        scene.grid = .init(zoomLevel.lattice)
    }
}

internal extension ViewModel {
    
    func handle(leftClick hit: Hit) {
        
        manager.surface(elevate: .rainforest,
                        keys: hit.vertex.vertices + [hit.vertex])
    }
    
    func handle(rightClick hit: Hit) {
        
        manager.surface(lower: [hit.vertex])
    }
}

extension ViewModel: @MainActor SceneManagerDelegate {
    
    internal func sceneManager(didApply manager: SceneManager) {
        
        document.updateChangeCount(.changeDone)
    }
    
    internal func sceneManager(didUndo manager: SceneManager) {
        
        document.updateChangeCount(.changeUndone)
    }
}
