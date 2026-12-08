//
//  ApiConfig.swift
//  Bankodemia
//
//  Created by javier pineda on 01/12/26.
//

import Foundation

struct ApiConfig {
    let baseURL: URL
    let timeout: TimeInterval
    let isLoggingEnabled: Bool
    
    init(baseURL: URL,
         timeout: TimeInterval = 30,
         isLoggingEnabled: Bool = ApiConfig.isDebugBuild) {
        self.baseURL = baseURL
        self.timeout = timeout
        self.isLoggingEnabled = isLoggingEnabled
    }
}

extension ApiConfig {
    static let projectId = "bankapp-e47b0"
    static let region = "us-central1"
    
    static var production: ApiConfig {
        ApiConfig(
            baseURL: URL(string: "https://\(region)-\(projectId).cloudfunctions.net/api")!)
    }
    
    static var isDebugBuild: Bool {
    #if DEBUG
            return true
    #else
            return false
    #endif
    }
}
