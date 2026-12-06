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

internal protocol WorldEditorContainerDelegate: AnyObject {
    
    func worldEditorContainer(_ container: WorldEditorContainer,
                              didSelect selection: Document.Selection)
}

internal class WorldEditorContainer: NSViewController, NSMenuDelegate {
    
    private lazy var editorView = with(EditorView(.x2,
                                                  self)) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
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

extension WorldEditorContainer: EditorViewDataSource {}
