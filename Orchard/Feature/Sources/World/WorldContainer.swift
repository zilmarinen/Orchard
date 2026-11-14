//
//  WorldContainer.swift
//
//  Created by Zack Brown on 09/07/2025.
//

import Alluvium
import AppKit
import Base
import Deltille
import Design

public protocol WorldContainerDelegate: NSWindowController {
    
    func worldContainer(_ container: WorldContainer,
                        didRequestEditingFor selection: Document.Selection)
}

public class WorldContainer: NSSplitViewController,
                                       @preconcurrency HasToolbar {
    
    public lazy var toolbar = Toolbar(eventHandler: self)
    
    private lazy var sidebarContainer = WorldSidebarContainer(viewModel: viewModel,
                                                              delegate: self)
    private lazy var editorContainer = WorldEditorContainer(viewModel: viewModel,
                                                            delegate: self)
    private lazy var inspectorContainer = WorldInspectorContainer(viewModel: viewModel,
                                                                  delegate: self)
    
    private lazy var sidebarItem = with(NSSplitViewItem(sidebarWithViewController: sidebarContainer)) {
        
        $0.maximumThickness = .defaultSidebarThickness
        $0.minimumThickness = .defaultSidebarThickness
    }
    
    private lazy var editorItem = with(NSSplitViewItem(viewController: editorContainer)) {
    
        $0.canCollapse = false
        $0.canCollapseFromWindowResize = false
    }
    
    private lazy var inspectorItem = with(NSSplitViewItem(inspectorWithViewController: inspectorContainer)) {
        
        $0.maximumThickness = .defaultSidebarThickness
        $0.minimumThickness = .defaultSidebarThickness
    }
    
    private let viewModel: WorldViewModel
    private weak var delegate: WorldContainerDelegate?
    
    public init(triangle: Triangle,
                document: Document,
                delegate: WorldContainerDelegate) {
        
        self.viewModel = .init(triangle: triangle,
                               document: document)
        self.delegate = delegate
        
        super.init(nibName: nil,
                   bundle: nil)
        
        title = "World"
        
        insertSplitViewItem(sidebarItem,
                            at: splitViewItems.count)
        insertSplitViewItem(editorItem,
                            at: splitViewItems.count)
        insertSplitViewItem(inspectorItem,
                            at: splitViewItems.count)
    }
    
    @available(*, unavailable)
    required public init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

extension WorldContainer: @MainActor ToolbarDelegate {
    
    public func toolbar(_ toolbar: Toolbar,
                        itemFor item: NSToolbarItem.Item) -> NSToolbarItem? {
        
        switch item {
            
        case .editorSettings:
            
            editorContainer.settingsToolbarItem
            
        default: fatalError("Invalid toolbar item \(item)")
        }
    }
    
    public func toolbar(defaultItemIdentifiers toolbar: Toolbar) -> [NSToolbarItem.Identifier] {
        
        [.toggleSidebar,
         .sidebarTrackingSeparator,
         .flexibleSpace,
         .editorSettings,
         .inspectorTrackingSeparator,
         .flexibleSpace,
         .toggleInspector]
    }
}

extension WorldContainer {
    
    private func presentDeletionAlert(selection: Document.Selection) {
        
        switch selection {
            
        case .region(let triangle): presentDeleteRegionAlert(triangle: triangle)
        case .zone(let triangle): presentDeleteZoneAlert(triangle: triangle)
        default: fatalError("Invalid selection for deletion \(selection)")
        }
    }
    
    private func presentDeleteRegionAlert(triangle: Triangle) {
        
        guard let window = delegate?.window,
              let intermediate = viewModel.region(intermediate: triangle) else { return }
        
        let alert = NSAlert(type: .deleteRegion(identifier: intermediate.displayName),
                            buttons: [.cancel,
                                      .deleteRegion])
        
        alert.beginSheetModal(for: window) { [weak self] response in
            
            guard let self,
                  response != .alertFirstButtonReturn else { return }
            
            do {
                
                try self.viewModel.delete(region: triangle)
            }
            catch {
                
                self.delegate?.present(error: error)
            }
            
            self.viewModel.updateDefaultSelection()
            
            // When item is deleted;
            // - reload sidebar
            // - reload editor
            // - select appropriate inspector view
            
            self.sidebarContainer.reload()
            self.editorContainer.reload()
            self.inspectorContainer.reload()
        }
    }
    
    private func presentDeleteZoneAlert(triangle: Triangle) {
        
        guard let window = delegate?.window,
              let intermediate = viewModel.zone(intermediate: triangle) else { return }
        
        let alert = NSAlert(type: .deleteZone(identifier: intermediate.displayName),
                            buttons: [.cancel,
                                      .deleteZone])
        
        alert.beginSheetModal(for: window) { [weak self] response in
            
            guard let self,
                  response != .alertFirstButtonReturn else { return }
            
            do {
                
                try self.viewModel.delete(zone: triangle)
            }
            catch {
                
                self.delegate?.present(error: error)
            }
            
            self.viewModel.updateDefaultSelection()
            
            // When item is deleted;
            // - reload sidebar
            // - reload editor
            // - select appropriate inspector view
            
            self.sidebarContainer.reload()
            self.editorContainer.reload()
            self.inspectorContainer.reload()
        }
    }
}

extension WorldContainer: @preconcurrency WorldSidebarContainerDelegate {
    
    func worldSidebarContainer(_ container: WorldSidebarContainer,
                               didRequestDeletionFor selection: Document.Selection) {
        
        presentDeletionAlert(selection: selection)
    }
    
    func worldSidebarContainer(_ container: WorldSidebarContainer,
                               didRequestEditingFor selection: Document.Selection) {
        
        delegate?.worldContainer(self,
                                 didRequestEditingFor: selection)
    }
    
    internal func worldSidebarContainer(_ container: WorldSidebarContainer,
                                        didSelect selection: Document.Selection) {
        
        viewModel.update(selection: selection)
        
        // When item is selected from sidebar;
        // - focus editor view
        // - select appropriate inspector view
        //   - show inspector view if hidden
        
        editorContainer.focus()
        inspectorContainer.reload()
        
        inspectorItem.isCollapsed = false
    }
}

extension WorldContainer: @preconcurrency WorldEditorContainerDelegate {
    
    internal func worldEditorContainer(_ container: WorldEditorContainer,
                                       didSelect selection: Document.Selection) {
        
        viewModel.update(selection: selection)
        
        // When item is selected from editor;
        // - select appropriate item in sidebar
        // - focus editor view
        // - select appropriate inspector view
        //   - show inspector view if hidden
        
        sidebarContainer.reload()
        editorContainer.focus()
        inspectorContainer.reload()
        
        inspectorItem.isCollapsed = false
    }
}

extension WorldContainer: @preconcurrency WorldInspectorContainerDelegate {
    
    internal func worldInspectorContainer(_ container: WorldInspectorContainer,
                                          didRequestDeletionFor selection: Document.Selection) {
        
        presentDeletionAlert(selection: selection)
    }
    
    internal func worldInspectorContainer(_ container: WorldInspectorContainer,
                                          didRequestEditingFor selection: Document.Selection) {
        
        delegate?.worldContainer(self,
                                 didRequestEditingFor: selection)
    }
    
    internal func worldInspectorContainer(_ container: WorldInspectorContainer,
                                          didUpdate selection: Document.Selection) {
        
        // When item properties are modified from inspector;
        // - select appropriate item in sidebar
        // - focus editor view
        
        sidebarContainer.reload()
        editorContainer.focus()
    }
}
