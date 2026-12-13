//
//  SurfaceOptionsContainer.swift
//  Feature
//
//  Created by Zack Brown on 13/12/2026.
//

import Alluvium
import AppKit
import Base
import Design

internal class SurfaceOptionsContainer: NSViewController {
    
    private lazy var stackView = with(NSStackView()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.spacing = .spacing
        $0.orientation = .vertical
        $0.alignment = .leading
        $0.distribution = .fill
        $0.setHuggingPriority(.defaultHigh,
                              for: .horizontal)
        $0.setHuggingPriority(.defaultLow,
                              for: .vertical)
        
        $0.addArrangedSubview(biomeControl)
        $0.addArrangedSubview(colorPaletteControl)
    }
    
    private lazy var biomeControl = with(PopUpControl(title: "Biome",
                                                      values: viewModel.biomes,
                                                      selected: viewModel.biome)) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        
        $0.valueDidChange = { [weak self] value in
        
            guard let self else { return }
            
            self.viewModel.update(biome: value)
            
            self.colorPaletteControl.value = viewModel.biome.colorPalette
        }
    }
    
    private lazy var colorPaletteControl = with(ColorPaletteControl(value: viewModel.biome.colorPalette)) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
    }
    
    private let viewModel: ToolOptionsViewModel
    
    internal init(viewModel: ToolOptionsViewModel) {
        
        self.viewModel = viewModel
        
        super.init(nibName: nil,
                   bundle: nil)
    }
    
    @available(*, unavailable)
    required public init?(coder: NSCoder) {
        
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
    
        super.viewDidLoad()
        
        view.addSubview(stackView)
        
        NSLayoutConstraint.activate([
        
            stackView.topAnchor.constraint(equalTo: view.topAnchor),
            stackView.leftAnchor.constraint(equalTo: view.leftAnchor),
            stackView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            stackView.rightAnchor.constraint(equalTo: view.rightAnchor)
        ])
    }
}
