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
import Proscenium

internal protocol WorldEditorContainerDelegate: AnyObject {
    
    func worldEditorContainer(_ container: WorldEditorContainer,
                              didSelect selection: Document.Selection)
}

internal class WorldEditorContainer: NSViewController, NSMenuDelegate {
    
    private lazy var editorView = with(ProsceniumView(eventHandler: self)) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.scene.grid = .init(viewModel.zoomLevel.lattice)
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
    required init?(coder _: NSCoder) {
        
        fatalError("init(coder:) has not been implemented")
    }
    
    override internal func viewDidLoad() {
        
        super.viewDidLoad()
        
        view.addSubview(editorView)
        
        NSLayoutConstraint.activate([editorView.topAnchor.constraint(equalTo: view.topAnchor),
                                     editorView.leftAnchor.constraint(equalTo: view.leftAnchor),
                                     editorView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
                                     editorView.rightAnchor.constraint(equalTo: view.rightAnchor)])
        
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

internal extension WorldEditorContainer {
    
    // MARK: Keyboard Events
    
    override func keyDown(with event: NSEvent) {
        
        guard !event.isARepeat,
              let keyCode = KeyCode(rawValue: event.keyCode) else { return }
        
        switch keyCode {
            
        case .one: editorView.scene.grid = .init(4.0)
        case .two: editorView.scene.grid = .init(8.0)
        case .three: editorView.scene.grid = .init(16.0)
        default:
            
            return super.keyDown(with: event)
        }
        
        editorView.becomeDirty()
    }
    
    // MARK: Mouse / Trackpad Events
    
    override func mouseUp(with event: NSEvent) {
        
        super.mouseUp(with: event)
        
//        let point = editorView.convert(event.locationInWindow,
//                                       from: nil)
//
//        let hit = editorView.hit(point)
//
//        viewModel.scene.set(water: .ocean,
//                            1,
//                            for: hit.tile)
//
//        editorView.becomeDirty()
    }
    
    override func rightMouseUp(with event: NSEvent) {
        
        super.rightMouseUp(with: event)
        
//        let point = editorView.convert(event.locationInWindow,
//                                       from: nil)
//
//        let hit = editorView.hit(point)
//
//        viewModel.scene.set(surface: .boreal,
//                            1,
//                            for: hit.vertex)
//
//        editorView.becomeDirty()
    }
    
    override func mouseDragged(with event: NSEvent) {
        
        super.mouseDragged(with: event)
        
        //
    }
    
    override func rightMouseDragged(with event: NSEvent) {
        
        super.rightMouseDragged(with: event)
        
        editorView.pan(camera: .init(x: event.deltaX,
                                     y: event.deltaY))
    }
    
    override func mouseMoved(with event: NSEvent) {
        
        super.mouseMoved(with: event)
        
//        let point = editorView.convert(event.locationInWindow,
//                                       from: nil)
//
//        toolbarView.cursorControl.hit = editorView.hit(point)
    }
    
    override func scrollWheel(with event: NSEvent) {
        
        super.scrollWheel(with: event)
        
        guard event.hasPreciseScrollingDeltas,
              event.phase != [] || event.momentumPhase != [] else {
            
            guard abs(event.scrollingDeltaX) > 0.0 else { return }
            
            let alternate = event.modifierFlags.contains(.shift)
            
            return editorView.pan(camera: .init(x: alternate ? 0.0 : event.scrollingDeltaX,
                                                y: alternate ? event.scrollingDeltaX : 0.0))
        }
        
        editorView.pan(camera: .init(x: event.scrollingDeltaX,
                                     y: event.scrollingDeltaY))
    }
}

extension WorldEditorContainer: @MainActor ProsceniumViewEventHandler {
    
    internal func prosceniumView(didMoveFocus _: ProsceniumView,
                                 from _: Triangle,
                                 to _: Triangle) {
        
        //
    }
}
