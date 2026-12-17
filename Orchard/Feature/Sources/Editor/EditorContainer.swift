//
//  EditorContainer.swift
//  Feature
//
//  Created by Zack Brown on 15/12/2026.
//

import AppKit
import Base
import Deltille
import Harvest
import Proscenium

public protocol EditorContainerDataSource: NSViewController {
 
    func editorContainer(_ container: EditorContainer,
                         regionFor tile: Triangle) -> Region?
}

public protocol EditorContainerDelegate: NSViewController {
    
    func editorContainer(_ container: EditorContainer,
                         mouseMoved hit: Hit)
}

public class EditorContainer: NSViewController {
    
    // MARK: Gesture Recognisers
    
    private lazy var leftClickGestureRecognizer = with(NSClickGestureRecognizer()) {
        
        $0.target = self
        $0.action = #selector(clickGestureRecognizer(_:))
        $0.buttonMask = ButtonMask.left.rawValue
    }
    
    private lazy var rightClickGestureRecognizer = with(NSClickGestureRecognizer()) {
        
        $0.target = self
        $0.action = #selector(clickGestureRecognizer(_:))
        $0.buttonMask = ButtonMask.right.rawValue
    }
    
    private lazy var panGestureRecognizer = with(NSPanGestureRecognizer()) {
        
        $0.target = self
        $0.action = #selector(panGestureRecognizer(_:))
        $0.buttonMask = ButtonMask.both.rawValue
    }
    
    // MARK: Editor
    
    private lazy var editor = with(SceneView(eventHandler: self)) {
            
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.scene = viewModel.scene
    }
 
    private let viewModel: ViewModel
    private weak var dataSource: EditorContainerDataSource?
    private weak var delegate: EditorContainerDelegate?
    
    public init(document: Document,
                dataSource: EditorContainerDataSource,
                delegate: EditorContainerDelegate) {
        
        self.viewModel = .init(document: document)
        self.dataSource = dataSource
        self.delegate = delegate
        
        super.init(nibName: nil,
                   bundle: nil)
    }
    
    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        
        fatalError("init(coder:) has not been implemented")
    }
    
    override public func viewDidLoad() {
        
        super.viewDidLoad()
        
        view.addSubview(editor)
     
        editor.addGestureRecognizer(leftClickGestureRecognizer)
        editor.addGestureRecognizer(rightClickGestureRecognizer)
        editor.addGestureRecognizer(panGestureRecognizer)
        
        NSLayoutConstraint.activate([editor.topAnchor.constraint(equalTo: view.topAnchor),
                                     editor.leftAnchor.constraint(equalTo: view.leftAnchor),
                                     editor.bottomAnchor.constraint(equalTo: view.bottomAnchor),
                                     editor.rightAnchor.constraint(equalTo: view.rightAnchor)])
    }
}

public extension EditorContainer {
 
    func reload() {
        
        for tile in viewModel.focus.disc(1) {
            
            guard let region = dataSource?.editorContainer(self,
                                                           regionFor: tile) else { continue }
            
            viewModel.scene.merge(region: region)
        }
    }
    
    func focus(_ tile: Triangle,
               _ scale: Scale) {
        
        editor.focus(tile,
                     scale)
    }
}

public extension EditorContainer {
    
    // MARK: Keyboard Events
    
    override func keyDown(with event: NSEvent) {
        
        guard !event.isARepeat,
              let keyCode = KeyCode(rawValue: event.keyCode) else { return }
        
        switch keyCode {
            
        case .one: viewModel.update(zoomLevel: .x1)
        case .two: viewModel.update(zoomLevel: .x2)
        case .three: viewModel.update(zoomLevel: .x4)
        default:
            
            return super.keyDown(with: event)
        }
        
        editor.becomeDirty()
    }
    
    // MARK: Mouse / Trackpad Events
    
    override func mouseMoved(with event: NSEvent) {
        
        super.mouseMoved(with: event)
        
        let point = editor.convert(event.locationInWindow,
                                   from: nil)

        delegate?.editorContainer(self,
                                  mouseMoved: editor.hit(point))
    }
    
    override func scrollWheel(with event: NSEvent) {
        
        super.scrollWheel(with: event)
        
        guard event.hasPreciseScrollingDeltas,
              event.phase != [] || event.momentumPhase != [] else {
            
            guard abs(event.scrollingDeltaX) > 0.0 else { return }
            
            let alternate = event.modifierFlags.contains(.shift)
            
            return editor.pan(camera: .init(x: alternate ? 0.0 : event.scrollingDeltaX,
                                            y: alternate ? event.scrollingDeltaX : 0.0))
        }
        
        editor.pan(camera: .init(x: -event.scrollingDeltaX,
                                 y: -event.scrollingDeltaY))
    }
}

private extension EditorContainer {
    
    @objc
    func clickGestureRecognizer(_ sender: NSClickGestureRecognizer) {
        
        let point = editor.convert(sender.location(in: nil),
                                   from: nil)
        
        let hit = editor.hit(point)
        
        switch sender {
            
        case leftClickGestureRecognizer:
            
            viewModel.handle(leftClick: hit)
            
        case rightClickGestureRecognizer:
            
            viewModel.handle(rightClick: hit)
            
        default: fatalError("Invalid gesture recogniser")
        }
        
        editor.becomeDirty()
    }
    
    @objc
    func panGestureRecognizer(_ sender: NSPanGestureRecognizer) {
        
        switch sender {
            
        case panGestureRecognizer:
            
            let translation = panGestureRecognizer.translation(in: view)
            
            sender.setTranslation(.zero,
                                  in: view)
            
            editor.pan(camera: .init(x: -translation.x,
                                     y: translation.y))
            
        default: fatalError("Invalid gesture recogniser")
        }
    }
}

extension EditorContainer: @MainActor SceneViewEventHandler {
    
    public func sceneView(didMoveFocus view: SceneView,
                          from previous: Triangle,
                          to focus: Triangle) {
        
        viewModel.update(focus: focus)
        
        reload()
    }
}
