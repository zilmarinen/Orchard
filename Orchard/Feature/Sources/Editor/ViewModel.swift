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
        
//        switch viewModel.tool {
//
//        case .foliage:
//
//            break
//
//        case .surface:
//
//            let sample = sceneManager.sample(surface: hit.vertex)?.elevation ?? 0
//
//            sceneManager.set(surface: viewModel.biome,
//                             sample + 1,
//                             for: hit.vertex)
//
//        case .water:
//
//            let sample = sceneManager.sample(water: hit.tile)?.elevation ?? 0
//
//            sceneManager.set(water: viewModel.fluid,
//                             sample + 1,
//                             for: hit.tile)
//        }
    }
    
    func handle(rightClick hit: Hit) {
        
//        switch viewModel.tool {
//
//        case .foliage:
//
//            break
//
//        case .surface:
//
//            let sample = sceneManager.sample(surface: hit.vertex)?.elevation ?? 0
//
//            sceneManager.set(surface: viewModel.biome,
//                             sample - 1,
//                             for: hit.vertex)
//
//        case .water:
//
//            let sample = sceneManager.sample(water: hit.tile)?.elevation ?? 0
//
//            sceneManager.set(water: viewModel.fluid,
//                             sample - 1,
//                             for: hit.tile)
//        }
    }
}

//private extension ViewModel {
//    
//    func apply(_ command: EditorCommand) {
//            
////        command.apply(in: scene)
////        
////        view.becomeDirty()
////        
////        undoManager?.registerUndo(withTarget: self) { target in
////            
////            target.undo(command)
////        }
////
////        document.updateChangeCount(.changeDone)
////
////        delegate?.sceneManager(self,
////                               didApply: command)
//    }
//    
//    func undo(_ command: EditorCommand) {
//        
////        command.undo(in: scene)
////        
////        view.becomeDirty()
////        
////        undoManager?.registerUndo(withTarget: self) { target in
////            
////            target.apply(command)
////        }
////
////        document.updateChangeCount(.changeUndone)
////
////        delegate?.sceneManager(self,
////                               didUndo: command)
//    }
//}
