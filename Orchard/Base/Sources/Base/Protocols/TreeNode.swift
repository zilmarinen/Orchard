//
//  TreeNode.swift
//
//  Created by Zack Brown on 18/07/2025.
//

import AppKit
import Foundation

public protocol TreeNode: Equatable, Hashable {
    
    var displayName: String { get }
    var image: NSImage? { get }
    
    var isGroup: Bool { get }
    var isLeaf: Bool { get }
    
    var children: [any TreeNode]? { get }
    var childCount: Int { get }
    
    func child(at index: Int) -> any TreeNode
    func contains(child: any TreeNode) -> Bool
}

public extension TreeNode {
    
    var isGroup: Bool { false }
    
    var isLeaf: Bool { childCount == 0 }
    
    var childCount: Int { children?.count ?? 0 }
    
    func child(at index: Int) -> any TreeNode {
        
        guard let children,
              index < childCount else { fatalError("Invalid child index") }
        
        return children[index]
    }
    
    func contains(child: any TreeNode) -> Bool {
        
        guard let children else { return false }
        
        for node in children {
            
            if node.isEqual(to: child) {
                
                return true
            }
        }
        
        return false
    }
    
    func isEqual<T: Equatable>(to rhs: T) -> Bool {
        
        guard let lhs = self as? T else { return false }
        
        return lhs == rhs
    }
}
