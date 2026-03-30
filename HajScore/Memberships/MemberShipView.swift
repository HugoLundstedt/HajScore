//
//  MemberShipView.swift
//  HajScore
//
//  Created by Hugo Lundstedt on 2023-08-04.
//

import SwiftUI
import RevenueCat

@MainActor
class MemberShipViewModel: ObservableObject {
    
    @Published var currentUser: CustomerInfo? = nil
    @Published var currentOfferingsGold: Offering? = nil
    @Published var currentOfferingsPlatinum: Offering? = nil
    @Published var showError: Bool = false
    
    func fetchUserInfo() {
        Task {
            await AppSessionStore.shared.refreshRevenueCatIfNeeded(minInterval: 0)
            self.currentUser = AppSessionStore.shared.revenueCatInfo
        }
    }
    func buySubscription(package: Package) {
        Purchases.shared.purchase(package: package) { (transaction, customerInfo, error, userCancelled) in
            if customerInfo?.entitlements["Guld"]?.isActive == true {
            // Unlock that great "pro" content
          }
        }
    }
    func getCurrentSubscriptionGold() {
        Purchases.shared.getOfferings { offerings, error in
            if let offer = offerings?.offering(identifier: "Gold"), error == nil {
                self.currentOfferingsGold = offer
            }
        }
    }
    func getCurrentSubscriptionPlatinum() {
        Purchases.shared.getOfferings { offerings, error in
            if let offer = offerings?.offering(identifier: "Platinum"), error == nil {
                self.currentOfferingsPlatinum = offer
            }
        }
    }
    func restorePurchases() {
        Purchases.shared.restorePurchases { customerInfo, error in
            Task { @MainActor [weak self] in
                guard let self else { return }
                if error != nil { self.showError = true } else {
                    self.currentUser = customerInfo
                    if let customerInfo {
                        AppSessionStore.shared.updateRevenueCat(customerInfo)
                    }
                }
            }
        }
    }
}

struct MemberShipView: View {
    
    @StateObject var viewModel = MemberShipViewModel()
    @State var showCancel = false
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color("Color").edgesIgnoringSafeArea(.all)
                if viewModel.currentOfferingsPlatinum != nil {
                    ForEach(viewModel.currentOfferingsPlatinum!.availablePackages) { off in
                        if SubscriptionEntitlement.hasPlatinum(viewModel.currentUser) {
                            VStack {
                                ZStack(alignment: .bottom) {
                                    MembershipView2()
                                    Button {
                                        showCancel = true
                                    } label: {
                                        ZStack {
                                            Rectangle()
                                                .frame(maxWidth: .infinity)
                                                .frame(height: min(88, max(72, geo.size.height * 0.1)))
                                                .cornerRadius(30)
                                                .padding(.horizontal, IPhoneLayoutMetrics.horizontalPadding(width: geo.size.width))
                                                .foregroundColor(.white)
                                                .shadow(radius: 20)
                                            Text("Avbryt köp")
                                                .customFont(.headline)
                                                .foregroundColor(.red)
                                        }
                                    }
                                }
                                Spacer()
                                    .frame(height: max(geo.size.height * 0.12, 72))
                            }
                        } else {
                            VStack {
                                ZStack(alignment: .bottom) {
                                    MembershipViews()
                                    Button {
                                        viewModel.buySubscription(package: off)
                                    } label: {
                                        ZStack {
                                            Rectangle()
                                                .frame(maxWidth: .infinity)
                                                .frame(height: min(88, max(72, geo.size.height * 0.1)))
                                                .cornerRadius(30)
                                                .padding(.horizontal, IPhoneLayoutMetrics.horizontalPadding(width: geo.size.width))
                                                .foregroundColor(.white)
                                                .shadow(radius: 20)
                                            Text("Köp: 49kr/månad")
                                                .customFont(.headline)
                                                .foregroundColor(.black)
                                        }
                                    }
                                }
                                Spacer()
                                    .frame(height: max(geo.size.height * 0.12, 72))
                            }
                        }
                    }
                }
            }
        }
        .onAppear {
            viewModel.fetchUserInfo()
            viewModel.getCurrentSubscriptionGold()
            viewModel.getCurrentSubscriptionPlatinum()
        }
        .alert("Fel vid avbrytning av abonnemang", isPresented: $viewModel.showError) {
        }
        .alert("Är du säker på att du vill avbryta ditt abonnemang?", isPresented: $showCancel) {
            Button("Avbryt medlemskap") {
                viewModel.restorePurchases()
            }
            Button("Tillbaka") { }
        }
    }
}

struct MemberShipView_Previews: PreviewProvider {
    static var previews: some View {
        MemberShipView()
    }
}
