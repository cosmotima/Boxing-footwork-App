//
//  SuperWallManager.swift
//  Boxing footwork App
//
//  Created by Timur on 16.01.2025.
//

import Foundation
import SuperwallKit

final class SuperWallManager {
    static let shared = SuperWallManager()
    
    private init() {
    }
    
    func registerEvenet(event: String) {
        Superwall.shared.register(event: event)
    }
    
}
