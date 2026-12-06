//
//  StackContainerViewController.swift
//
//  Created by Zack Brown on 09/07/2025.
//

import Alluvium
import AppKit
import Base

open class StackContainerViewController: NSViewController {
    
    public enum Position {
        
        case start
        case end
        case index(_: Int)
        case after(viewController: NSViewController)
        case before(viewController: NSViewController)
    }
    
    internal lazy var stackView = with(NSStackView()) {
        
        $0.translatesAutoresizingMaskIntoConstraints = false
        $0.spacing = 0
        $0.distribution = .equalSpacing
    }
    
    private var childContainerViews: [ObjectIdentifier: NSView] = [:]
    
    public init(orientation: NSUserInterfaceLayoutOrientation = .vertical) {
        
        super.init(nibName: nil,
                   bundle: nil)
        
        stackView.orientation = orientation
    }
    
    @available(*, unavailable)
    public required init?(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override open func viewDidLoad() {
        
        super.viewDidLoad()
        
        view.addSubview(stackView)
        
        stackView.pinEdges(to: view)
    }
}

extension StackContainerViewController {
    
    public func insert(viewController: NSViewController,
                       at position: Position = .end) {
        
        let insertionIndex: Int = switch position {
            
        case .start: 0
            
        case .end: children.count
            
        case let .index(index):
            
            min(index, children.count)
            
        case let .after(viewController):
            
            if let vcIndex = index(of: viewController) {
                
                vcIndex + 1
                
            } else {
                
                children.count
            }
            
        case let .before(viewController):
            
            if let vcIndex = index(of: viewController) {
                
                vcIndex
                
            } else {
                
                children.count
            }
        }
        
        insert(viewController: viewController,
               at: insertionIndex)
    }
    
    public func insert(viewController: NSViewController,
                       at index: Int) {
        
        addChild(viewController)
        
        viewController.view.translatesAutoresizingMaskIntoConstraints = false
        
        let objectIdentifier = ObjectIdentifier(viewController)
        
        childContainerViews[objectIdentifier] = viewController.view
        
        stackView.insertArrangedSubview(viewController.view,
                                        at: index)
    }
    
    func index(of viewController: NSViewController) -> Int? {
        
        let objectIdentifier = ObjectIdentifier(viewController)
        
        guard let containerView = childContainerViews[objectIdentifier] else { return nil }
        
        return stackView.arrangedSubviews.firstIndex(of: containerView)
    }
    
    func viewController(at index: Int) -> NSViewController? {
        
        guard stackView.arrangedSubviews.indices.contains(index) else { return nil }
        
        let containerView = stackView.arrangedSubviews[index]
        
        return children.first { $0.view.superview == containerView }
    }
}
