//
//  WorldViewModel.swift
//
//  Created by Zack Brown on 24/07/2025.
//

import Alluvium
import AppKit
import Base
import Deltille
import Harvest
import Silhouette
import ToolOptions

@MainActor
internal class WorldViewModel {
    
    internal let toolOptions = ToolOptionsViewModel()
    
    private(set) var zoomLevel: ZoomLevel = .x2
    
    private(set) var contents: [any TreeNode] = []
    
    private(set) var selection: Document.Selection = .none
    
    private(set) unowned(unsafe) var document: Document
    
    internal init(triangle: Triangle,
                  document: Document) {
        
        self.document = document
        
        guard let intermediate = document.region(intermediate: triangle) else {
            
            updateDefaultSelection()
            
            return
        }
        
        self.selection = .region(triangle: intermediate.triangle)
    }
}

extension WorldViewModel {
    
    func load() {
        
        // TODO:
    }
    
    func reload() {
        
        let regions = OutlineViewNode(displayName: "Regions",
                                      image: NSImage(icon: .triangleFill),
                                      children: Array(document.regionIntermediates.values))
        
        contents = [OutlineViewNode(displayName: "World",
                                    children: [regions],
                                    isGroup: true)]
    }
}

extension WorldViewModel {
    
    // MARK: Biome
    
    var biome: Biome {
        
        toolOptions.biome
    }
    
    // MARK: Fluid
    
    var fluid: Fluid {
        
        toolOptions.fluid
    }
    
    // MARK: Selection
    
    func update(selection value: Document.Selection) {
        
        selection = value
    }
    
    func updateDefaultSelection() {
        
        guard let region = document.regionIntermediates.values.first else {
            
            selection = .none
            
            return
        }
        
        selection = .region(triangle: region.triangle)
    }
    
    // MARK: Tool
    
    var tool: Tool {
        
        toolOptions.tool
    }
    
    func update(tool value: Tool) {
        
        toolOptions.update(tool: value)
    }
    
    // MARK: Region Intermediate
    
    func region(intermediate triangle: Triangle) -> RegionIntermediate? {
        
        document.region(intermediate: triangle)
    }
    
    // MARK: Zone Intermediate
    
    func zone(intermediate triangle: Triangle) -> ZoneIntermediate? {
        
        document.zone(intermediate: triangle)
    }
    
    // MARK: Regions
    
    func region(for triangle: Triangle) throws -> Region? {
        
        try document.region(for: triangle)
    }
    
    func delete(region triangle: Triangle) throws {
        
        try document.delete(region: triangle)
    }
    
    func save(region: Region) throws {
        
        try document.save(region: region)
    }
    
    // MARK: Zones
    
    func delete(zone _: Triangle) throws {
        
        // try document.delete(zone: triangle)
    }
}
