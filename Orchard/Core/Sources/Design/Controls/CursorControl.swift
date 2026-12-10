//
//  CursorControl.swift
//  Core
//
//  Created by Zack Brown on 10/12/2026.
//

import Alluvium
import AppKit
import Base
import Deltille
import Proscenium

public class CursorControl: NSControl {
    
    private lazy var contentView = with(NSView()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        
        $0.addSubview(button)
    }
    
    private lazy var stackView = with(NSStackView()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.orientation = .horizontal
        $0.alignment = .centerY
        $0.distribution = .fill
        $0.spacing = .spacing
        $0.addArrangedSubview(modeLabel)
        $0.addArrangedSubview(xLabel)
        $0.addArrangedSubview(yLabel)
        $0.addArrangedSubview(zLabel)
    }
    
    private lazy var button = with(NSButton()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.setButtonType(.momentaryPushIn)
        $0.isBordered = true
        $0.refusesFirstResponder = true
        $0.target = self
        $0.action = #selector(button(_:))
        $0.title = ""
        $0.addSubview(stackView)
    }
    
    private lazy var modeLabel = with(NSTextField()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.font = .monospacedDigitSystemFont(ofSize: NSFont.smallSystemFontSize,
                                             weight: .regular)
        $0.textColor = .labelColor
        $0.isEditable = false
        $0.isBordered = false
        $0.maximumNumberOfLines = 1
        $0.backgroundColor = .clear
        $0.alignment = .center
        $0.stringValue = cursorMode.id
    }
    
    private lazy var xLabel = with(NSTextField()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.font = .monospacedDigitSystemFont(ofSize: NSFont.smallSystemFontSize,
                                             weight: .regular)
        $0.textColor = .labelColor
        $0.isEditable = false
        $0.isBordered = false
        $0.maximumNumberOfLines = 1
        $0.backgroundColor = .clear
        $0.alignment = .center
    }
    
    private lazy var yLabel = with(NSTextField()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.font = .monospacedDigitSystemFont(ofSize: NSFont.smallSystemFontSize,
                                             weight: .regular)
        $0.textColor = .labelColor
        $0.isEditable = false
        $0.isBordered = false
        $0.maximumNumberOfLines = 1
        $0.backgroundColor = .clear
        $0.alignment = .center
    }
    
    private lazy var zLabel = with(NSTextField()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.font = .monospacedDigitSystemFont(ofSize: NSFont.smallSystemFontSize,
                                             weight: .regular)
        $0.textColor = .labelColor
        $0.isEditable = false
        $0.isBordered = false
        $0.maximumNumberOfLines = 1
        $0.backgroundColor = .clear
        $0.alignment = .center
    }
    
    public var hit: Hit = .init(.zero) {
        
        didSet {
            
            update()
        }
    }
    
    public var cursorMode: CursorMode = .tile {
        
        didSet {
            
            update()
            
            modeLabel.stringValue = cursorMode.id
        }
    }
    
    public init() {
        
        super.init(frame: .zero)
        
        addSubview(contentView)
        
        NSLayoutConstraint.activate([contentView.topAnchor.constraint(equalTo: topAnchor),
                                     contentView.leftAnchor.constraint(equalTo: leftAnchor),
                                     contentView.bottomAnchor.constraint(equalTo: bottomAnchor),
                                     contentView.rightAnchor.constraint(equalTo: rightAnchor),
                                     
                                     button.topAnchor.constraint(equalTo: contentView.topAnchor,
                                                                 constant: .padding),
                                     button.leftAnchor.constraint(equalTo: contentView.leftAnchor,
                                                                  constant: .spacing),
                                     button.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
                                     button.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
                                     
                                     stackView.topAnchor.constraint(equalTo: button.topAnchor),
                                     stackView.leftAnchor.constraint(equalTo: button.leftAnchor,
                                                                     constant: .padding),
                                     stackView.centerXAnchor.constraint(equalTo: button.centerXAnchor),
                                     stackView.centerYAnchor.constraint(equalTo: button.centerYAnchor),
                                     
                                     xLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: .labelSize),
                                     yLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: .labelSize),
                                     zLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: .labelSize)])
        
        update()
    }
    
    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        
        fatalError("init(coder:) has not been implemented")
    }
}

private extension CursorControl {
    
    @objc
    func button(_: NSButton) {
        
        cursorMode = cursorMode == .tile ? .vertex : .tile
    }
    
    func update() {
        
        switch cursorMode {
            
        case .tile:
            
            xLabel.stringValue = "\(hit.tile.x)"
            yLabel.stringValue = "\(hit.tile.y)"
            zLabel.stringValue = "\(hit.tile.z)"
            
        case .vertex:
            
            xLabel.stringValue = "\(hit.vertex.x)"
            yLabel.stringValue = "\(hit.vertex.y)"
            zLabel.stringValue = "\(hit.vertex.z)"
        }
    }
}
