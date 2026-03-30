//
//  IPhoneLayoutMetrics.swift
//  HajScore
//
//  Layout helpers for iPhone widths (not iPad / Mac).
//

import SwiftUI

enum IPhoneLayoutMetrics {

    /// Side margins for full-width content.
    static func horizontalPadding(width: CGFloat) -> CGFloat {
        switch width {
        case ..<340: return 12
        case ..<375: return 16
        case ..<393: return 18
        default: return min(28, width * 0.055)
        }
    }

    /// Centered column max width (comfortable on Pro Max).
    static func contentMaxWidth(width: CGFloat) -> CGFloat {
        min(420, width - horizontalPadding(width: width) * 2)
    }

    static func logoSide(width: CGFloat) -> CGFloat {
        min(88, max(52, width * 0.19))
    }

    static func sectionSpacing(width: CGFloat) -> CGFloat {
        switch width {
        case ..<360: return 14
        case ..<390: return 18
        default: return 24
        }
    }

    static func glassCardInnerPadding(width: CGFloat) -> CGFloat {
        switch width {
        case ..<360: return 14
        case ..<400: return 18
        default: return 20
        }
    }

    static func tabBarOuterPadding(width: CGFloat) -> CGFloat {
        max(8, min(22, width * 0.045))
    }

    static func challengeHeroCircle(width: CGFloat) -> CGFloat {
        min(143, max(110, width * 0.36))
    }

    static func primaryButtonVerticalPadding(width: CGFloat) -> CGFloat {
        width < 360 ? 13 : 16
    }

    static func scrollBottomInset(width: CGFloat) -> CGFloat {
        width < 370 ? 20 : 28
    }

    /// Difficulty filter chips on category screen (horizontal scroll on narrow phones).
    static func difficultyChipWidth(width: CGFloat) -> CGFloat {
        min(84, max(68, width * 0.21))
    }
}
