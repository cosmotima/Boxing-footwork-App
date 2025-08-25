//
//  AnalyticsManager.swift
//  HistoricalStepstracker
//
//  Created by Timur on 24.09.2024.
//

import Foundation
import FirebaseAnalytics

final class AnalyticsManager {
    static let shared = AnalyticsManager()
    
    private init() {
        
    }
    
//    func logTransaction(transaction: Transaction) {
//        Analytics.logTransaction(transaction)
//    }
//    
    func logEvent(name: String, parameters: [String:Any]? = nil) {
        Analytics.logEvent(name, parameters: parameters)
    }
    
    func setUserProperty(value: String?, property: String){
        Analytics.setUserProperty(value, forName: property)
    }
}
