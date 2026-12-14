//
//  ToolOptionsViewModel.swift
//  Feature
//
//  Created by Zack Brown on 13/12/2026.
//

import Base
import Container
import Deltille
import Harvest

@MainActor
public class ToolOptionsViewModel {
    
    private(set) public var tool: Tool = .surface
    
    private(set) public var biome: Biome = .deciduous
    private(set) public var fluid: Fluid = .ocean
    
    public init() {
        
        //
    }
}

public extension ToolOptionsViewModel {
    
    // MARK: Biome
    
    var biomes: [Biome] {
        
        Biome.allCases
    }
    
    func update(biome value: Biome) {
        
        biome = value
    }
    
    // MARK: Tool
    
    func update(tool value: Tool) {
        
        tool = value
    }
}
