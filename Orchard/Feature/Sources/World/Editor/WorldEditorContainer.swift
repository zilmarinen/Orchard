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
import Editor
import Harvest
import Proscenium
import ToolOptions

internal protocol WorldEditorContainerDelegate: NSViewController {
    
    func worldEditorContainer(_ container: WorldEditorContainer,
                              didSelect selection: Document.Selection)
}

internal class WorldEditorContainer: ContainerViewController {
    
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
    
    // MARK: Editor
    
    private lazy var editorContainer = EditorContainer(document: viewModel.document,
                                                       dataSource: self,
                                                       delegate: self)
    
    private let viewModel: ViewModel
    private weak var delegate: WorldEditorContainerDelegate?
    
    internal init(viewModel: ViewModel,
                  delegate: WorldEditorContainerDelegate) {
        
        self.viewModel = viewModel
        self.delegate = delegate
        
        super.init()
        
        set(content: editorContainer)
    }
    
    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        
        fatalError("init(coder:) has not been implemented")
    }
    
    override internal func viewDidLoad() {
        
        super.viewDidLoad()
        
        view.addSubview(toolButton)
        view.addSubview(optionsButton)
        view.addSubview(cursorControl)
        view.addSubview(viewButton)
        
        NSLayoutConstraint.activate([toolButton.centerYAnchor.constraint(equalTo: cursorControl.centerYAnchor),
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
        
        editorContainer.reload()
    }
    
    internal func focus() {
        
        switch viewModel.selection {
            
        case .region(let triangle):
            
            editorContainer.focus(triangle,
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
}

//extension WorldEditorContainer: @MainActor SceneManagerDataSource {
//    
//    internal func sceneManager(_ manager: SceneManager,
//                               regionFor tile: Triangle) -> Region? {
//        
//        do {
//            
//            return try viewModel.region(for: tile)
//        }
//        catch {
//            
//            print("Error loading \(tile.id): \(error)")
//            return nil
//        }
//    }
//}
//
//extension WorldEditorContainer: @MainActor SceneManagerDelegate {
//    
//    internal func sceneManager(_ manager: SceneManager,
//                               didApply command: EditorCommand) {
//        
//        if let region = sceneManager.scene.region(for: sceneManager.focus) {
//            
//            do {
//                
//                try viewModel.save(region: region)
//            }
//            catch {
//                
//                print("Error saving region: \(error)")
//            }
//        }
//        
//        viewModel.document.updateChangeCount(.changeDone)
//    }
//    
//    internal func sceneManager(_ manager: SceneManager,
//                               didUndo command: EditorCommand) {
//        
//        viewModel.document.updateChangeCount(.changeUndone)
//    }
//}

extension WorldEditorContainer: EditorContainerDataSource {
    
    internal func editorContainer(_ container: EditorContainer,
                                  regionFor tile: Triangle) -> Region? {
        
        try? viewModel.region(for: tile)
    }
}

extension WorldEditorContainer: EditorContainerDelegate {
    
    internal func editorContainer(_ container: EditorContainer,
                                  mouseMoved hit: Hit) {
        
        cursorControl.hit = hit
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
