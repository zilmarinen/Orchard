//
//  ToolOptionsContainer.swift
//  Feature
//
//  Created by Zack Brown on 13/12/2026.
//

import AppKit
import Base
import Container
import Deltille
import Harvest

public class ToolOptionsContainer: ContainerViewController {
    
    private let viewModel: ToolOptionsViewModel
    
    public init(viewModel: ToolOptionsViewModel) {
        
        self.viewModel = viewModel
        
        super.init()
    }
    
    public override func viewDidLoad() {
        
        super.viewDidLoad()
        
        switch viewModel.tool {
            
        case .foliage:
            
            break
            
        case .surface:
            
            set(content: SurfaceOptionsContainer(viewModel: viewModel))
            
        case .water:
            
            break
        }
    }
}
