//
//  NSImage.swift
//
//  Created by Zack Brown on 23/07/2025.
//

import AppKit

public extension NSImage {
    
    enum Icon: String {
        
        case bridge = "distribute.horizontal"
        case building
        case chevronBackward = "chevron.backward"
        case circle
        case circlebadge
        case hammer
        case hexagon
        case footprint = "grid"
        case mountain = "mountain.2"
        case paintbrush = "paintbrush.pointed"
        case path = "point.topleft.down.to.point.bottomright.curvepath"
        case pin = "mappin.and.ellipse"
        case ruler
        case slider = "slider.horizontal.3"
        case square
        case stairs
        case `switch` = "switch.2"
        case rhombus
        case tree
        case triangle
        case triangleFill = "triangle.fill"
        case waves = "water.waves"
    }
    
    convenience init?(icon: Icon) {
        
        self.init(systemSymbolName: icon.rawValue,
                  accessibilityDescription: icon.rawValue)
    }
}
