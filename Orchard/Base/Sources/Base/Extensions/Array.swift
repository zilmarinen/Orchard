//
//  Array.swift
//
//  Created by Zack Brown on 06/08/2025.
//

public extension [any TreeNode] {
    
    func parent(for child: Element) -> Element? {
        
        for node in self {
            
            if node.contains(child: child) {
                
                return node
            }
            
            if let parent = node.children?.parent(for: child) {
                
                return parent
            }
        }
        
        return nil
    }
}
