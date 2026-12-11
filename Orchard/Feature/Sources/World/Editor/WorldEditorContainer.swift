//
//  WorldEditorContainer.swift
//
//  Created by Zack Brown on 10/07/2025.
//

import Apiary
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

internal class WorldEditorContainer: NSViewController {
    
    // MARK: Gesture Recognisers
    
    private lazy var leftClickGestureRecognizer = with(NSClickGestureRecognizer()) {
        
        $0.target = self
        $0.action = #selector(clickGestureRecognizer(_:))
    }
    
    private lazy var rightClickGestureRecognizer = with(NSClickGestureRecognizer()) {
        
        $0.target = self
        $0.action = #selector(clickGestureRecognizer(_:))
        $0.buttonMask = 0x2 //RMB
    }
    
    private lazy var panGestureRecognizer = with(NSPanGestureRecognizer()) {
        
        $0.target = self
        $0.action = #selector(panGestureRecognizer(_:))
        $0.buttonMask = 0x3
    }
    
    // MARK: Editor
    
    private lazy var editorView = with(SceneView(eventHandler: self)) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.scene = scene
    }
    
    private lazy var cursorControl = with(CursorControl()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.refusesFirstResponder = true
    }
    
    private lazy var latticeButton = with(NSButton()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.font = .monospacedDigitSystemFont(ofSize: NSFont.smallSystemFontSize,
                                             weight: .regular)
        $0.setButtonType(.momentaryPushIn)
        $0.isBordered = false
        $0.refusesFirstResponder = true
        $0.target = self
        $0.action = #selector(button(_:))
        $0.image = .init(icon: .switch)
        $0.imageScaling = .scaleProportionallyUpOrDown
    }
    
    // MARK: Scene
    
    private lazy var scene = EditorScene(viewModel.zoomLevel.lattice)
    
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
        view.addSubview(cursorControl)
        view.addSubview(latticeButton)
        
        view.addGestureRecognizer(leftClickGestureRecognizer)
        view.addGestureRecognizer(rightClickGestureRecognizer)
        view.addGestureRecognizer(panGestureRecognizer)
        
        NSLayoutConstraint.activate([editorView.topAnchor.constraint(equalTo: view.topAnchor),
                                     editorView.leftAnchor.constraint(equalTo: view.leftAnchor),
                                     editorView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
                                     editorView.rightAnchor.constraint(equalTo: view.rightAnchor),
                                     
                                     cursorControl.bottomAnchor.constraint(equalTo: view.bottomAnchor,
                                                                           constant: -.spacing),
                                     cursorControl.rightAnchor.constraint(equalTo: latticeButton.leftAnchor,
                                                                          constant: -.spacing),
                                     
                                     latticeButton.centerYAnchor.constraint(equalTo: cursorControl.centerYAnchor),
                                     latticeButton.widthAnchor.constraint(equalToConstant: .buttonSize),
                                     latticeButton.rightAnchor.constraint(equalTo: view.rightAnchor,
                                                                          constant: -.spacing)])
        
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
    
    @objc
    func button(_ sender: NSButton) {
        
        switch sender {
            
        case latticeButton:
            
            let viewController = EmptyViewController(text: "Orchard")
            
            present(viewController,
                    asPopoverRelativeTo: sender.bounds,
                    of: sender,
                    preferredEdge: .minY,
                    behavior: .transient)
            
        default: fatalError("Invalid button sender")
        }
    }
    
    @objc
    func clickGestureRecognizer(_ sender: NSClickGestureRecognizer) {
        
        switch sender {
            
        case leftClickGestureRecognizer:
            
            let point = editorView.convert(sender.location(in: nil),
                                           from: nil)
            
            let hit = editorView.hit(point)
            
            scene.set(surface: .boreal,
                      (scene.sample(surface: hit.vertex)?.elevation ?? 0) + 1,
                      for: hit.vertex)
            
            editorView.becomeDirty()
            
        case rightClickGestureRecognizer:
            
            print("RMB")
            
        default: fatalError("Invalid gesture recogniser")
        }
    }
    
    @objc
    func panGestureRecognizer(_ sender: NSPanGestureRecognizer) {
        
        switch sender {
            
        case panGestureRecognizer:
            
            let translation = panGestureRecognizer.translation(in: view)
            
            sender.setTranslation(.zero, in: view)
            
            editorView.pan(camera: translation)
            
        default: fatalError("Invalid gesture recogniser")
        }
    }
}

internal extension WorldEditorContainer {
    
    // MARK: Keyboard Events
    
    override func keyDown(with event: NSEvent) {
        
        guard !event.isARepeat,
              let keyCode = KeyCode(rawValue: event.keyCode) else { return }
        
        switch keyCode {
            
        case .one: editorView.scene.grid = .init(ZoomLevel.x1.lattice)
        case .two: editorView.scene.grid = .init(ZoomLevel.x2.lattice)
        case .three: editorView.scene.grid = .init(ZoomLevel.x4.lattice)
        default:
            
            return super.keyDown(with: event)
        }
        
        editorView.becomeDirty()
    }
    
    // MARK: Mouse / Trackpad Events
    
    override func mouseMoved(with event: NSEvent) {
        
        super.mouseMoved(with: event)
        
        let point = editorView.convert(event.locationInWindow,
                                       from: nil)

        cursorControl.hit = editorView.hit(point)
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

extension WorldEditorContainer: @MainActor SceneViewEventHandler {
    
    internal func sceneView(didMoveFocus _: SceneView,
                            from previous: Triangle,
                            to focus: Triangle) {
        
        print("sceneView didMoveFocus from \(previous.id) to \(focus.id)")
    }
}
