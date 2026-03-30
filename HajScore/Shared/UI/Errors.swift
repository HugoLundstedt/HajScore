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

extension Error {
    /// Kort svensk text för uppladdnings-/nätverksfel (detaljer loggas med `AppLogger`).
    var userFacingUploadMessage: String {
        let ns = self as NSError
        if ns.domain == NSURLErrorDomain {
            switch ns.code {
            case NSURLErrorNotConnectedToInternet, NSURLErrorNetworkConnectionLost, NSURLErrorTimedOut,
                 NSURLErrorCannotFindHost, NSURLErrorCannotConnectToHost, NSURLErrorDataNotAllowed:
                return "Ingen eller instabil uppkoppling. Kontrollera Wi‑Fi eller mobildata och försök igen."
            default:
                break
            }
        }
        return "Uppladdningen kunde inte slutföras. Försök igen om en stund."
    }
}
