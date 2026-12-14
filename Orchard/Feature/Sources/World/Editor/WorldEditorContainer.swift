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
import ToolOptions

internal protocol WorldEditorContainerDelegate: AnyObject {
    
    func worldEditorContainer(_ container: WorldEditorContainer,
                              didSelect selection: Document.Selection)
}

internal class WorldEditorContainer: NSViewController {
    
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
    
    // MARK: Controls
    
    private lazy var toolButton = with(NSButton()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.font = .monospacedDigitSystemFont(ofSize: NSFont.smallSystemFontSize,
                                             weight: .regular)
        $0.setButtonType(.momentaryPushIn)
        $0.isBordered = true
        $0.refusesFirstResponder = true
        $0.target = self
        $0.action = #selector(button(_:))
        $0.image = viewModel.tool.image
        $0.title = viewModel.tool.id
        $0.bezelColor = viewModel.tool.color
        $0.imageHugsTitle = true
        $0.imagePosition = .imageLeading
    }
    
    private lazy var optionsButton = with(NSButton()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.font = .monospacedDigitSystemFont(ofSize: NSFont.smallSystemFontSize,
                                             weight: .regular)
        $0.setButtonType(.momentaryPushIn)
        $0.isBordered = true
        $0.refusesFirstResponder = true
        $0.target = self
        $0.action = #selector(button(_:))
        $0.image = .init(icon: .slider)
    }
    
    private lazy var cursorControl = with(CursorControl()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.refusesFirstResponder = true
    }
    
    private lazy var viewButton = with(NSButton()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.font = .monospacedDigitSystemFont(ofSize: NSFont.smallSystemFontSize,
                                             weight: .regular)
        $0.setButtonType(.momentaryPushIn)
        $0.isBordered = true
        $0.refusesFirstResponder = true
        $0.target = self
        $0.action = #selector(button(_:))
        $0.image = .init(icon: .switch)
    }
    
    // MARK: Scene Manager
    
    private lazy var sceneManager = SceneManager(viewModel.zoomLevel.lattice,
                                                 viewModel.document.undoManager,
                                                 self,
                                                 self)
    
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
        
        view.addSubview(sceneManager.view)
        view.addSubview(toolButton)
        view.addSubview(optionsButton)
        view.addSubview(cursorControl)
        view.addSubview(viewButton)
        
        view.addGestureRecognizer(leftClickGestureRecognizer)
        view.addGestureRecognizer(rightClickGestureRecognizer)
        view.addGestureRecognizer(panGestureRecognizer)
        
        NSLayoutConstraint.activate([sceneManager.view.topAnchor.constraint(equalTo: view.topAnchor),
                                     sceneManager.view.leftAnchor.constraint(equalTo: view.leftAnchor),
                                     sceneManager.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
                                     sceneManager.view.rightAnchor.constraint(equalTo: view.rightAnchor),
                                     
                                     toolButton.centerYAnchor.constraint(equalTo: cursorControl.centerYAnchor),
                                     toolButton.leftAnchor.constraint(equalTo: view.leftAnchor,
                                                                      constant: .padding),
                                     
                                     optionsButton.centerYAnchor.constraint(equalTo: cursorControl.centerYAnchor),
                                     optionsButton.leftAnchor.constraint(equalTo: toolButton.rightAnchor,
                                                                         constant: .padding),
                                     
                                     cursorControl.bottomAnchor.constraint(equalTo: view.bottomAnchor,
                                                                           constant: -.spacing),
                                     cursorControl.rightAnchor.constraint(equalTo: viewButton.leftAnchor,
                                                                          constant: -.spacing),
                                     
                                     viewButton.centerYAnchor.constraint(equalTo: cursorControl.centerYAnchor),
                                     viewButton.widthAnchor.constraint(equalToConstant: .buttonSize),
                                     viewButton.rightAnchor.constraint(equalTo: view.rightAnchor,
                                                                       constant: -.padding)])
        
        reload()
    }
    
    internal func reload() {
        
        sceneManager.reload()
    }
    
    internal func focus() {
        
        switch viewModel.selection {
            
        case .region(let triangle):
            
            sceneManager.focus(triangle,
                               .region)
            
        case .none: break
            
        default: fatalError("Invalid selection")
        }
    }
}

private extension WorldEditorContainer {
    
    @objc
    func button(_ sender: NSButton) {
        
        switch sender {
            
        case viewButton:
            
            let viewController = EmptyViewController(text: "Orchard")
            
            present(viewController,
                    asPopoverRelativeTo: sender.bounds,
                    of: sender,
                    preferredEdge: .minY,
                    behavior: .transient)
            
        case toolButton:
            
            presentToolMenu(from: sender)
            
        case optionsButton:
            
            presentToolOptions(from: sender)
            
        default: fatalError("Invalid button sender")
        }
    }
    
    @objc
    func clickGestureRecognizer(_ sender: NSClickGestureRecognizer) {
        
        let point = sceneManager.view.convert(sender.location(in: nil),
                                              from: nil)
        
        let hit = sceneManager.view.hit(point)
        
        switch sender {
            
        case leftClickGestureRecognizer:
            
            handle(leftClick: hit)
            
        case rightClickGestureRecognizer:
            
            handle(rightClick: hit)
            
        default: fatalError("Invalid gesture recogniser")
        }
    }
    
    @objc
    func panGestureRecognizer(_ sender: NSPanGestureRecognizer) {
        
        switch sender {
            
        case panGestureRecognizer:
            
            let translation = panGestureRecognizer.translation(in: view)
            
            sender.setTranslation(.zero,
                                  in: view)
            
            sceneManager.view.pan(camera: translation)
            
        default: fatalError("Invalid gesture recogniser")
        }
    }
    
    func presentToolMenu(from sender: NSView) {
        
        let toolsMenu = ToolMenu(viewModel.tool,
                                 self)
        
        toolsMenu.popUp(positioning: toolsMenu.items.last,
                        at: sender.bounds.origin,
                        in: sender)
    }
    
    func presentToolOptions(from sender: NSView) {
        
        let container = ToolOptionsContainer(viewModel: viewModel.toolOptions)

        present(container,
                asPopoverRelativeTo: sender.bounds,
                of: sender,
                preferredEdge: .minY,
                behavior: .transient)
    }
    
    func handle(leftClick hit: Hit) {
        
        switch viewModel.tool {
            
        case .foliage:
            
            break
            
        case .surface:
            
            let sample = sceneManager.sample(surface: hit.vertex)?.elevation ?? 0
            
            sceneManager.set(surface: viewModel.biome,
                             sample + 1,
                             for: hit.vertex)
            
        case .water:
            
            let sample = sceneManager.sample(water: hit.tile)?.elevation ?? 0
            
            sceneManager.set(water: viewModel.fluid,
                             sample + 1,
                             for: hit.tile)
        }
    }
    
    func handle(rightClick hit: Hit) {
        
        switch viewModel.tool {
            
        case .foliage:
            
            break
            
        case .surface:
            
            let sample = sceneManager.sample(surface: hit.vertex)?.elevation ?? 0
            
            sceneManager.set(surface: viewModel.biome,
                             sample - 1,
                             for: hit.vertex)
            
        case .water:
            
            let sample = sceneManager.sample(water: hit.tile)?.elevation ?? 0
            
            sceneManager.set(water: viewModel.fluid,
                             sample - 1,
                             for: hit.tile)
        }
    }
}

internal extension WorldEditorContainer {
    
    // MARK: Keyboard Events
    
    override func keyDown(with event: NSEvent) {
        
        guard !event.isARepeat,
              let keyCode = KeyCode(rawValue: event.keyCode) else { return }
        
        switch keyCode {
            
        case .one: sceneManager.view.scene.grid = .init(ZoomLevel.x1.lattice)
        case .two: sceneManager.view.scene.grid = .init(ZoomLevel.x2.lattice)
        case .three: sceneManager.view.scene.grid = .init(ZoomLevel.x4.lattice)
        default:
            
            return super.keyDown(with: event)
        }
        
        sceneManager.view.becomeDirty()
    }
    
    // MARK: Mouse / Trackpad Events
    
    override func mouseMoved(with event: NSEvent) {
        
        super.mouseMoved(with: event)
        
        let point = sceneManager.view.convert(event.locationInWindow,
                                       from: nil)

        cursorControl.hit = sceneManager.view.hit(point)
    }
    
    override func scrollWheel(with event: NSEvent) {
        
        super.scrollWheel(with: event)
        
        guard event.hasPreciseScrollingDeltas,
              event.phase != [] || event.momentumPhase != [] else {
            
            guard abs(event.scrollingDeltaX) > 0.0 else { return }
            
            let alternate = event.modifierFlags.contains(.shift)
            
            return sceneManager.view.pan(camera: .init(x: alternate ? 0.0 : event.scrollingDeltaX,
                                                       y: alternate ? event.scrollingDeltaX : 0.0))
        }
        
        sceneManager.view.pan(camera: .init(x: event.scrollingDeltaX,
                                            y: event.scrollingDeltaY))
    }
}

extension WorldEditorContainer: @MainActor SceneManagerDataSource {
    
    internal func sceneManager(_ manager: SceneManager,
                               regionFor tile: Triangle) -> Region? {
        
        do {
            
            return try viewModel.region(for: tile)
        }
        catch {
            
            print("Error loading \(tile.id): \(error)")
            return nil
        }
    }
}

extension WorldEditorContainer: @MainActor SceneManagerDelegate {
    
    internal func sceneManager(_ manager: SceneManager,
                               didApply command: EditorCommand) {
        
        if let region = sceneManager.scene.region(for: sceneManager.focus) {
            
            do {
                
                try viewModel.save(region: region)
            }
            catch {
                
                print("Error saving region: \(error)")
            }
        }
        
        viewModel.document.updateChangeCount(.changeDone)
    }
    
    internal func sceneManager(_ manager: SceneManager,
                               didUndo command: EditorCommand) {
        
        viewModel.document.updateChangeCount(.changeUndone)
    }
}

extension WorldEditorContainer: @MainActor ToolMenuEventHandler {
    
    internal func toolMenu(_ menu: ToolMenu,
                           didSelect tool: Tool) {
        
        viewModel.update(tool: tool)
        
        toolButton.image = viewModel.tool.image
        toolButton.title = viewModel.tool.id
        toolButton.bezelColor = viewModel.tool.color
    }
}
