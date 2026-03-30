//
//  Errors.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-07-04.
//

import Foundation
import SwiftUI

enum UserError: Error {
    case failedLoading
    case failedUpload
    
    var description: String {
        switch self {
        case .failedLoading:
            return "Appen kunde inte laddas, starta om appen eller försök igen."
        case .failedUpload:
            return "Videon kunde inte laddas upp, kontrolletra din anslutning och försök igen."
        }
    }
}
