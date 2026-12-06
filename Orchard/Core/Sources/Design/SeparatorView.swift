//
//  SeparatorView.swift
//  Core
//
//  Created by Zack Brown on 07/02/2026.
//

import AppKit
import Base

public class SeparatorView: NSView {
    
    public required init() {
        
        super.init(frame: .zero)
        
        wantsLayer = true
        layer?.backgroundColor = NSColor.separatorColor.cgColor
        setContentHuggingPriority(.defaultHigh,
                                  for: .vertical)
        
        NSLayoutConstraint.activate([heightAnchor.constraint(equalToConstant: 1.0)])
    }
    
    @available(*, unavailable)
    public required init?(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override public func viewWillMove(toSuperview newSuperview: NSView?) {
        
        super.viewWillMove(toSuperview: newSuperview)
        
        guard let superview else { return }
        
        NSLayoutConstraint.deactivate([leadingAnchor.constraint(equalTo: superview.leadingAnchor,
                                                                constant: .padding),
                                       trailingAnchor.constraint(equalTo: superview.trailingAnchor,
                                                                 constant: -.padding)])
    }
    
    override public func viewDidMoveToSuperview() {
        
        super.viewDidMoveToSuperview()
        
        guard let superview else { return }
        
        NSLayoutConstraint.activate([leadingAnchor.constraint(equalTo: superview.leadingAnchor,
                                                              constant: .padding),
                                     trailingAnchor.constraint(equalTo: superview.trailingAnchor,
                                                               constant: -.padding)])
    }
}
