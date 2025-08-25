import Foundation
import StoreKit

class SubscriptionManager: ObservableObject {
    static let shared = SubscriptionManager()

    @Published var isSubscribed = false {
        didSet {
            UserDefaults.standard.set(isSubscribed, forKey: "isSubscribed")
            print("📝 isSubscribed changed to: \(isSubscribed)")
        }
    }
    @Published var hasShownPaywallThisSession = false
    @Published var showPremiumLocks = true
    @Published var products: [Product] = []
    @Published var purchasedSubscriptions: [Product] = [] {
        didSet {
            print("📝 purchasedSubscriptions count: \(purchasedSubscriptions.count)")
        }
    }

    private init() {
        // Load saved subscription state
        self.isSubscribed = UserDefaults.standard.bool(forKey: "isSubscribed")
        print("🚀 SubscriptionManager initialized with isSubscribed: \(isSubscribed)")
        
        checkSubscriptionStatus()
        Task {
            await loadProducts()
            await updatePurchasedSubscriptions()
            await startTransactionListener()
        }
    }
    
    @MainActor
    private func startTransactionListener() async {
        for await result in Transaction.updates {
            if case .verified(let transaction) = result {
                print("🔄 Transaction update received for: \(transaction.productID)")
                await updatePurchasedSubscriptions()
            }
        }
    }
    
    @MainActor
    func loadProducts() async { 
        print("Started to load products")

        do {
            let products = try await Product.products(for: ["subscription.bfa.month", "subscription.bfa.year", "subscription.bfa.lifetime", "subscription.bfa.year.free", "subscription.bfa.monthlyplan", "subscription.bfa.weekly", "subscription.bfa.year.threedays"])
            self.products = products.sorted { $0.price < $1.price }
        } catch {
            print("Failed to load products: \(error)")
        }
    }
    
    
    @MainActor
    func updatePurchasedSubscriptions() async {
        // Clear existing purchases before checking current state
        purchasedSubscriptions.removeAll()
        
        var hasActiveSubscription = false
        var hasLifetimePurchase = false
        
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                // Check if transaction is revoked
                guard transaction.revocationDate == nil else {
                    print("🚫 Transaction \(transaction.productID) is revoked")
                    continue
                }
                
                if let product = self.products.first(where: { $0.id == transaction.productID }) {
                    // Handle lifetime purchase
                    if transaction.productID.contains("lifetime") {
                        hasLifetimePurchase = true
                        purchasedSubscriptions.append(product)
                        print("✅ Active lifetime purchase found: \(transaction.productID)")
                    }
                    // Handle recurring subscriptions
                    else if product.type == .autoRenewable {
                        // Check if subscription is currently active
                        if let expirationDate = transaction.expirationDate {
                            let now = Date()
                            if expirationDate > now {
                                hasActiveSubscription = true
                                purchasedSubscriptions.append(product)
                                print("✅ Active subscription found: \(transaction.productID), expires: \(expirationDate)")
                            } else {
                                print("⏰ Expired subscription: \(transaction.productID), expired: \(expirationDate)")
                            }
                        } else {
                            // No expiration date might indicate an issue or non-renewable
                            print("⚠️ Subscription \(transaction.productID) has no expiration date")
                        }
                    }
                    // Handle non-consumable products (if any)
                    else if product.type == .nonConsumable {
                        hasLifetimePurchase = true
                        purchasedSubscriptions.append(product)
                        print("✅ Active non-consumable purchase found: \(transaction.productID)")
                    }
                }
            }
        }
        
        // User is subscribed if they have either an active subscription OR a lifetime purchase
        isSubscribed = hasActiveSubscription || hasLifetimePurchase
        showPremiumLocks = !isSubscribed
        
        print("📊 Subscription Status:")
        print("   - Active recurring subscription: \(hasActiveSubscription)")
        print("   - Lifetime purchase: \(hasLifetimePurchase)")
        print("   - Overall subscribed: \(isSubscribed)")
        
        objectWillChange.send()
    }
    
    func checkSubscriptionStatus() {
        Task {
            await updatePurchasedSubscriptions()
        }
    }
    
    var hasActiveSubscription: Bool {
        !purchasedSubscriptions.isEmpty
    }
//    
//    func updateSubscriptionStatus() async {
//        do {
//            let customerInfo = try await Purchases.shared.customerInfo()
//            await MainActor.run {
//                self.isSubscribed = customerInfo.entitlements["proplan"]?.isActive == true
//                self.showPremiumLocks = !self.isSubscribed
//                self.objectWillChange.send()
//            }
//        } catch {
//            print("Error fetching customer info: \(error.localizedDescription)")
//        }
//    }
    
        func shouldShowPaywall() -> Bool {
            if isSubscribed || hasShownPaywallThisSession {
                return false
            }
            hasShownPaywallThisSession = true
            return true
        }
    
    // MARK: - Additional Subscription Helpers
    
    /// Check if user has a lifetime purchase specifically
    var hasLifetimePurchase: Bool {
        return purchasedSubscriptions.contains { product in
            product.id.contains("lifetime") || product.type == .nonConsumable
        }
    }
    
    /// Check if user has an active recurring subscription
    var hasActiveRecurringSubscription: Bool {
        return purchasedSubscriptions.contains { product in
            product.type == .autoRenewable
        }
    }
    
    /// Get the type of subscription the user has
    var subscriptionType: SubscriptionType {
        if hasLifetimePurchase {
            return .lifetime
        } else if hasActiveRecurringSubscription {
            if purchasedSubscriptions.contains(where: { $0.id.contains("yearly") }) {
                return .yearly
            } else if purchasedSubscriptions.contains(where: { $0.id.contains("weekly") }) {
                return .weekly
            } else {
                return .unknown
            }
        } else {
            return .none
        }
    }
    
    /// Force refresh subscription status (useful after purchases)
    func refreshSubscriptionStatus() async {
        await updatePurchasedSubscriptions()
    }
    
    // MARK: - Subscription Types

    enum SubscriptionType {
        case none
        case weekly
        case yearly
        case lifetime
        case unknown
        
        var displayName: String {
            switch self {
            case .none: return "No Subscription"
            case .weekly: return "Weekly"
            case .yearly: return "Yearly"
            case .lifetime: return "Lifetime"
            case .unknown: return "Unknown"
            }
        }
    }
   /* Class for using RevenueCat Paywall */
    
//    @Published var isSubscribed = false
//    @Published var hasShownPaywallThisSession = false
//    @Published var showPremiumLocks = true
//    
//    private init() {
//        checkSubscriptionStatus()
//    }
//    
//    func checkSubscriptionStatus() {
//        Task {
//            await updateSubscriptionStatus()
//        }
//    }
//    
//    func updateSubscriptionStatus() async {
//        do {
//            let customerInfo = try await Purchases.shared.customerInfo()
//            await MainActor.run {
//                self.isSubscribed = customerInfo.entitlements["proplan"]?.isActive == true
//                self.showPremiumLocks = !self.isSubscribed
//                self.objectWillChange.send()
//            }
//        } catch {
//            print("Error fetching customer info: \(error.localizedDescription)")
//        }
//    }
//    
//    func shouldShowPaywall() -> Bool {
//        if isSubscribed || hasShownPaywallThisSession {
//            return false
//        }
//        hasShownPaywallThisSession = true
//        return true
//    }
}
