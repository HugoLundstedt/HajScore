//
//  RewardedInterstitialAdView.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-09-06.
//

import GoogleMobileAds
import UIKit
import SwiftUI

class AdCoordinator: NSObject {
  private var ad: GADInterstitialAd?

  func loadAd() {
    GADInterstitialAd.load(
      withAdUnitID: "ca-app-pub-8825821841610764/2282740999", request: GADRequest()
    ) { ad, error in
      if let error = error {
        return print("Failed to load ad with error: \(error.localizedDescription)")
      }

      self.ad = ad
    }
  }

  func presentAd(from viewController: UIViewController) {
    guard let fullScreenAd = ad else {
      return print("Ad wasn't ready")
    }

    fullScreenAd.present(fromRootViewController: viewController)
  }
}

struct AdViewControllerRepresentable: UIViewControllerRepresentable {
  let viewController = UIViewController()

  func makeUIViewController(context: Context) -> some UIViewController {
    return viewController
  }

  func updateUIViewController(_ uiViewController: UIViewControllerType, context: Context) {
    // No implementation needed. Nothing to update.
  }
}

class RewardedAdCoordinator: NSObject, GADFullScreenContentDelegate {
  var rewardedAd: GADRewardedAd?

  func loadAd() {
    GADRewardedAd.load(
      withAdUnitID: "ca-app-pub-8825821841610764/1979895183",
      request: GADRequest()
    ) { ad, error in
      self.rewardedAd = ad
      self.rewardedAd?.fullScreenContentDelegate = self
    }
  }

  func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
    rewardedAd = nil
  }

  func showAd(
    from viewController: UIViewController,
    userDidEarnRewardHandler completion: @escaping (Int) -> Void
  ) {
    guard let rewardedAd = rewardedAd else {
      return print("Ad wasn't ready")
    }

    rewardedAd.present(fromRootViewController: viewController) {
      let reward = rewardedAd.adReward
      print("Reward amount: \(reward.amount)")
      completion(reward.amount.intValue)
    }
  }
}
