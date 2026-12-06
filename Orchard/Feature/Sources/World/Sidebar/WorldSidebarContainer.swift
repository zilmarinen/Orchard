//
//  WorldSidebarContainer.swift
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
import Silhouette

internal protocol WorldSidebarContainerDelegate: AnyObject {
    
    func worldSidebarContainer(_ container: WorldSidebarContainer,
                               didRequestDeletionFor selection: Document.Selection)
    
    func worldSidebarContainer(_ container: WorldSidebarContainer,
                               didSelect selection: Document.Selection)
}

internal class WorldSidebarContainer: ContainerViewController {
    
    // MARK: Menu Actions
    
    private lazy var deleteRegionAction = NSMenuItem(type: .deleteRegion,
                                                     target: self,
                                                     action: #selector(menuItem(_:)))
    
    private lazy var deleteZoneAction = NSMenuItem(type: .deleteZone,
                                                   target: self,
                                                   action: #selector(menuItem(_:)))
    
    private lazy var focusRegionAction = NSMenuItem(type: .focusRegion,
                                                    target: self,
                                                    action: #selector(menuItem(_:)))
    
    private lazy var focusZoneAction = NSMenuItem(type: .focusZone,
                                                  target: self,
                                                  action: #selector(menuItem(_:)),)
    
    // MARK: Menus
    
    private lazy var regionMenu = with(NSMenu(type: .editRegion)) {
        
        $0.addItem(focusRegionAction)
        $0.addItem(deleteRegionAction)
    }
    
    private lazy var zoneMenu = with(NSMenu(type: .editZone)) {
        
        $0.addItem(focusZoneAction)
        $0.addItem(deleteZoneAction)
    }
    
    private lazy var outlineViewController = OutlineViewController(delegate: self)
    
    private let viewModel: WorldViewModel
    private weak var delegate: WorldSidebarContainerDelegate?
    
    internal init(viewModel: WorldViewModel,
                  delegate: WorldSidebarContainerDelegate) {
        
        self.viewModel = viewModel
        self.delegate = delegate
        
        super.init()
    }
    
    internal override func viewDidLoad() {
        
        super.viewDidLoad()
        
        set(content: outlineViewController)
        
        reload()
    }
    
    internal func reload() {
        
        viewModel.reload()
        
        outlineViewController.reload()
        
        switch viewModel.selection {
            
        case .region(let triangle):
            
            guard let intermediate = viewModel.region(intermediate: triangle) else { return }
            
            outlineViewController.select(item: intermediate)
            
        default: break
        }
    }
}

extension WorldSidebarContainer {
    
    @objc
    internal func menuItem(_ sender: NSMenuItem) {
        
        switch sender {
            
        case deleteRegionAction,
             focusRegionAction:
            
            guard let item = sender.representedObject as? RegionIntermediate else { return }
            
            guard sender == deleteRegionAction else {
                
                delegate?.worldSidebarContainer(self,
                                                didSelect: .region(triangle: item.triangle))
                
                return
            }
            
            delegate?.worldSidebarContainer(self,
                                            didRequestDeletionFor: .region(triangle: item.triangle))
            
        case deleteZoneAction,
             focusZoneAction:
            
            guard let item = sender.representedObject as? ZoneIntermediate else { return }
            
            guard sender == deleteZoneAction else {
                
                delegate?.worldSidebarContainer(self,
                                                didSelect: .zone(triangle: item.triangle))
                
                return
            }
            
            delegate?.worldSidebarContainer(self,
                                            didRequestDeletionFor: .zone(triangle: item.triangle))
            
        default: fatalError("Invalid sender for menu item")
        }
    }
}

extension WorldSidebarContainer: @preconcurrency OutlineViewControllerDelegate {
    
    internal var contents: [any TreeNode] { viewModel.contents }
    
    internal func outlineViewController(_ controller: OutlineViewController,
                                        viewForItem item: any TreeNode) -> NSTableRowView? {
        
        guard !item.isGroup else {
        
            let view = SidebarGroupView()
            
            view.text = item.displayName
            
            return view
        }
        
        let view = SidebarItemView()
        
        view.text = item.displayName
        view.image = item.image
        view.badge = !item.isLeaf ? "\(item.childCount)" : nil
        
        return view
    }
    
    internal func outlineViewController(_ controller: OutlineViewController,
                                        didSelect item: any TreeNode,
                                        atIndex index: Int) {
        
        switch item {
            
        case let item as RegionIntermediate:
            
            delegate?.worldSidebarContainer(self,
                                            didSelect: .region(triangle: item.triangle))
            
        default:
            
            delegate?.worldSidebarContainer(self,
                                            didSelect: .none)
        }
    }
    
    internal func outlineViewController(_ controller: OutlineViewController,
                                        menuFor item: any TreeNode) -> NSMenu? {
        
        switch item {
            
        case let item as RegionIntermediate:
            
            regionMenu.title = item.displayName
            
            deleteRegionAction.representedObject = item
            focusRegionAction.representedObject = item
            
            return regionMenu
            
        case let item as ZoneIntermediate:
            
            zoneMenu.title = item.displayName
            
            deleteZoneAction.representedObject = item
            focusZoneAction.representedObject = item
            
            return zoneMenu
            
        default: return nil
        }
    }
}
