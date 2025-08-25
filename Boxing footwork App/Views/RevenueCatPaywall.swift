import SwiftUI
import RevenueCat
import RevenueCatUI

class CustomPurchasesDelegate: NSObject, PurchasesDelegate {
    let subscriptionManager: SubscriptionManager
    let onPurchaseComplete: () -> Void
    
    init(subscriptionManager: SubscriptionManager, onPurchaseComplete: @escaping () -> Void) {
        self.subscriptionManager = subscriptionManager
        self.onPurchaseComplete = onPurchaseComplete
        super.init()
    }
    
    func purchases(_ purchases: Purchases, receivedUpdated customerInfo: CustomerInfo) {
        print("Purchase delegate - Received customer info update")
        DispatchQueue.main.async {
            let wasSubscribed = self.subscriptionManager.isSubscribed
            self.subscriptionManager.isSubscribed = customerInfo.entitlements["proplan"]?.isActive == true
            self.subscriptionManager.showPremiumLocks = !self.subscriptionManager.isSubscribed
            
            if !wasSubscribed && self.subscriptionManager.isSubscribed {
                print("New subscription detected - triggering completion")
                self.onPurchaseComplete()
            }
        }
    }
}

struct RevenueCatPaywall: View {
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.requestReview) var requestReview
    @State private var purchasesDelegate: CustomPurchasesDelegate?
    
    var body: some View {
        PaywallView(displayCloseButton: true, performRestore: {
            return await checkSubscriptionStatus()
        })
        .onAppear {
            print("PaywallView appeared")
            setupPurchaseObserver()
        }
        .onDisappear {
            print("PaywallView disappeared")
            removePurchaseObserver()
        }
    }
    
    func setupPurchaseObserver() {
        Purchases.shared.delegate = nil
        
        purchasesDelegate = CustomPurchasesDelegate(
            subscriptionManager: subscriptionManager
        ) {
            print("Purchase completed - requesting review")
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                requestReview()
                presentationMode.wrappedValue.dismiss()
            }
        }
        Purchases.shared.delegate = purchasesDelegate
    }
    
    func removePurchaseObserver() {
        if Purchases.shared.delegate === purchasesDelegate {
            Purchases.shared.delegate = nil
        }
    }
    
    func checkSubscriptionStatus() async -> (success: Bool, error: Error?) {
        do {
            let customerInfo = try await Purchases.shared.customerInfo()
            print("Restore check - Customer info received")
            
            await MainActor.run {
                let wasSubscribed = subscriptionManager.isSubscribed
                subscriptionManager.isSubscribed = customerInfo.entitlements["proplan"]?.isActive == true
                subscriptionManager.showPremiumLocks = !subscriptionManager.isSubscribed
                
                if !wasSubscribed && subscriptionManager.isSubscribed {
                    print("Restore completed - requesting review")
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        requestReview()
                    }
                }
                
                if subscriptionManager.isSubscribed {
                    presentationMode.wrappedValue.dismiss()
                }
            }
            
            return (success: subscriptionManager.isSubscribed, error: nil)
        } catch {
            print("Error checking subscription status: \(error.localizedDescription)")
            return (success: false, error: error)
        }
    }
}

