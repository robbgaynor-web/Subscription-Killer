import SwiftUI
import Foundation
import UserNotifications
import StoreKit
import Vision
import PhotosUI
import VisionKit

// =============================================================================
// SUBSCRIPTION KILLER - GIGAFILE
// Single-file iOS app for tracking subscriptions
// =============================================================================

// MARK: - APP ENTRY POINT
@main
struct SubscriptionKillerApp: App {
    @StateObject private var store = SubscriptionStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .onAppear {
                    // Process any renewals that have passed since last app launch
                    store.processPassedRenewals()
                }
        }
    }
}

// =============================================================================
// MARK: - DATA MODELS
// =============================================================================

// MARK: - Item Type (Subscription vs Bill)
enum ItemType: String, Codable, CaseIterable, Identifiable {
    case subscription = "subscription"
    case bill = "bill"

    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .subscription: return "Subscription"
        case .bill: return "Bill"
        }
    }
    var pluralName: String {
        switch self {
        case .subscription: return "Subscriptions"
        case .bill: return "Bills"
        }
    }
}

// MARK: - Billing Cycle
enum BillingCycle: String, Codable, CaseIterable, Identifiable {
    case weekly = "weekly"
    case monthly = "monthly"
    case yearly = "yearly"

    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .weekly: return "Weekly"
        case .monthly: return "Monthly"
        case .yearly: return "Yearly"
        }
    }
    var shortName: String {
        switch self {
        case .weekly: return "wk"
        case .monthly: return "mo"
        case .yearly: return "yr"
        }
    }
}

// MARK: - Currency
enum Currency: String, Codable, CaseIterable, Identifiable {
    case usd = "USD"
    case eur = "EUR"
    case gbp = "GBP"
    case cad = "CAD"
    case aud = "AUD"
    case jpy = "JPY"
    case chf = "CHF"
    case inr = "INR"
    case mxn = "MXN"
    case brl = "BRL"
    case krw = "KRW"
    case cny = "CNY"
    case sgd = "SGD"
    case nzd = "NZD"

    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .usd: return "$"
        case .eur: return "€"
        case .gbp: return "£"
        case .cad: return "C$"
        case .aud: return "A$"
        case .jpy: return "¥"
        case .chf: return "Fr"
        case .inr: return "₹"
        case .mxn: return "MX$"
        case .brl: return "R$"
        case .krw: return "₩"
        case .cny: return "¥"
        case .sgd: return "S$"
        case .nzd: return "NZ$"
        }
    }
    var displayName: String {
        switch self {
        case .usd: return "US Dollar ($)"
        case .eur: return "Euro (€)"
        case .gbp: return "British Pound (£)"
        case .cad: return "Canadian Dollar (C$)"
        case .aud: return "Australian Dollar (A$)"
        case .jpy: return "Japanese Yen (¥)"
        case .chf: return "Swiss Franc (Fr)"
        case .inr: return "Indian Rupee (₹)"
        case .mxn: return "Mexican Peso (MX$)"
        case .brl: return "Brazilian Real (R$)"
        case .krw: return "South Korean Won (₩)"
        case .cny: return "Chinese Yuan (¥)"
        case .sgd: return "Singapore Dollar (S$)"
        case .nzd: return "New Zealand Dollar (NZ$)"
        }
    }
}

// MARK: - Payment Method
enum PaymentMethod: String, Codable, CaseIterable, Identifiable {
    case creditCard = "credit-card"
    case debitCard = "debit-card"
    case applePay = "apple-pay"
    case paypal = "paypal"
    case bankTransfer = "bank-transfer"
    case cash = "cash"
    case other = "other"

    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .creditCard: return "Credit Card"
        case .debitCard: return "Debit Card"
        case .applePay: return "Apple Pay"
        case .paypal: return "PayPal"
        case .bankTransfer: return "Bank Transfer"
        case .cash: return "Cash"
        case .other: return "Other"
        }
    }
    var icon: String {
        switch self {
        case .creditCard: return "creditcard.fill"
        case .debitCard: return "creditcard"
        case .applePay: return "apple.logo"
        case .paypal: return "p.circle.fill"
        case .bankTransfer: return "building.columns.fill"
        case .cash: return "dollarsign.circle.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }
}

// MARK: - Category (Shared for Subscriptions and Bills)
enum ItemCategory: String, Codable, CaseIterable, Identifiable {
    // Subscription-focused categories
    case streaming = "streaming"
    case entertainment = "entertainment"
    case sports = "sports"
    case medical = "medical"
    case content = "content"
    case publication = "publication"
    case blog = "blog"
    case techTool = "tech-tool"
    case music = "music"
    case general = "general"
    case exercise = "exercise"
    case personal = "personal"
    case work = "work"
    case kids = "kids"
    case sportsTeams = "sports-teams"
    case gymFees = "gym-fees"
    case tennis = "tennis"
    case hoa = "hoa"
    case restaurant = "restaurant"
    case grocery = "grocery"
    // Bill-focused categories
    case utilities = "utilities"
    case electric = "electric"
    case gas = "gas"
    case water = "water"
    case internet = "internet"
    case phone = "phone"
    case insurance = "insurance"
    case autoInsurance = "auto-insurance"
    case homeInsurance = "home-insurance"
    case healthInsurance = "health-insurance"
    case lifeInsurance = "life-insurance"
    case rent = "rent"
    case mortgage = "mortgage"
    case carPayment = "car-payment"
    case loanPayment = "loan-payment"
    case creditCard = "credit-card-bill"
    case taxes = "taxes"
    case childcare = "childcare"
    case education = "education"
    case petCare = "pet-care"
    case storage = "storage"
    case trash = "trash"
    case security = "security"
    case lawn = "lawn"
    case cleaning = "cleaning"

    var id: String { rawValue }
    var displayName: String {
        switch self {
        // Subscription categories
        case .streaming: return "Streaming"
        case .entertainment: return "Entertainment"
        case .sports: return "Sports"
        case .medical: return "Medical"
        case .content: return "Content"
        case .publication: return "Publication"
        case .blog: return "Blog"
        case .techTool: return "Tech Tool"
        case .music: return "Music"
        case .general: return "General"
        case .exercise: return "Exercise"
        case .personal: return "Personal"
        case .work: return "Work"
        case .kids: return "Kids"
        case .sportsTeams: return "Sports Teams"
        case .gymFees: return "Gym Fees"
        case .tennis: return "Tennis"
        case .hoa: return "HOA"
        case .restaurant: return "Restaurant"
        case .grocery: return "Grocery"
        // Bill categories
        case .utilities: return "Utilities"
        case .electric: return "Electric"
        case .gas: return "Gas"
        case .water: return "Water"
        case .internet: return "Internet"
        case .phone: return "Phone"
        case .insurance: return "Insurance"
        case .autoInsurance: return "Auto Insurance"
        case .homeInsurance: return "Home Insurance"
        case .healthInsurance: return "Health Insurance"
        case .lifeInsurance: return "Life Insurance"
        case .rent: return "Rent"
        case .mortgage: return "Mortgage"
        case .carPayment: return "Car Payment"
        case .loanPayment: return "Loan Payment"
        case .creditCard: return "Credit Card"
        case .taxes: return "Taxes"
        case .childcare: return "Childcare"
        case .education: return "Education"
        case .petCare: return "Pet Care"
        case .storage: return "Storage"
        case .trash: return "Trash"
        case .security: return "Security"
        case .lawn: return "Lawn Care"
        case .cleaning: return "Cleaning"
        }
    }
    var icon: String {
        switch self {
        // Subscription categories
        case .streaming: return "tv.fill"
        case .entertainment: return "film.fill"
        case .sports: return "sportscourt.fill"
        case .medical: return "cross.case.fill"
        case .content: return "doc.text.fill"
        case .publication: return "newspaper.fill"
        case .blog: return "text.bubble.fill"
        case .techTool: return "wrench.and.screwdriver.fill"
        case .music: return "music.note"
        case .general: return "square.grid.2x2.fill"
        case .exercise: return "figure.run"
        case .personal: return "person.fill"
        case .work: return "briefcase.fill"
        case .kids: return "figure.2.and.child.holdinghands"
        case .sportsTeams: return "trophy.fill"
        case .gymFees: return "dumbbell.fill"
        case .tennis: return "tennis.racket"
        case .hoa: return "house.fill"
        case .restaurant: return "fork.knife"
        case .grocery: return "cart.fill"
        // Bill categories
        case .utilities: return "bolt.fill"
        case .electric: return "lightbulb.fill"
        case .gas: return "flame.fill"
        case .water: return "drop.fill"
        case .internet: return "wifi"
        case .phone: return "phone.fill"
        case .insurance: return "shield.fill"
        case .autoInsurance: return "car.fill"
        case .homeInsurance: return "house.and.flag.fill"
        case .healthInsurance: return "heart.text.square.fill"
        case .lifeInsurance: return "person.badge.shield.checkmark.fill"
        case .rent: return "building.2.fill"
        case .mortgage: return "house.circle.fill"
        case .carPayment: return "car.circle.fill"
        case .loanPayment: return "banknote.fill"
        case .creditCard: return "creditcard.circle.fill"
        case .taxes: return "doc.text.fill"
        case .childcare: return "figure.and.child.holdinghands"
        case .education: return "graduationcap.fill"
        case .petCare: return "pawprint.fill"
        case .storage: return "archivebox.fill"
        case .trash: return "trash.fill"
        case .security: return "lock.shield.fill"
        case .lawn: return "leaf.fill"
        case .cleaning: return "sparkles"
        }
    }

    // Helper to get suggested categories for subscriptions
    static var subscriptionCategories: [ItemCategory] {
        [.streaming, .entertainment, .sports, .medical, .content, .publication, .blog,
         .techTool, .music, .general, .exercise, .personal, .work, .kids, .sportsTeams,
         .gymFees, .tennis, .hoa, .restaurant, .grocery]
    }

    // Helper to get suggested categories for bills
    static var billCategories: [ItemCategory] {
        [.utilities, .electric, .gas, .water, .internet, .phone, .insurance, .autoInsurance,
         .homeInsurance, .healthInsurance, .lifeInsurance, .rent, .mortgage, .carPayment,
         .loanPayment, .creditCard, .taxes, .childcare, .education, .petCare, .storage,
         .trash, .security, .lawn, .cleaning, .general]
    }
}

// Type alias for backward compatibility
typealias SubscriptionCategory = ItemCategory

// MARK: - History Entry Model
enum HistoryEntryType: String, Codable {
    case charge = "charge"
    case priceChange = "priceChange"
}

struct HistoryEntry: Identifiable, Codable, Equatable {
    let id: UUID
    let date: Date
    let type: HistoryEntryType
    let amount: Double
    let previousAmount: Double?  // Only for price changes
    let note: String?

    init(id: UUID = UUID(), date: Date = Date(), type: HistoryEntryType, amount: Double, previousAmount: Double? = nil, note: String? = nil) {
        self.id = id
        self.date = date
        self.type = type
        self.amount = amount
        self.previousAmount = previousAmount
        self.note = note
    }
}

// MARK: - Import Feature Models
struct DetectedSubscription: Identifiable {
    let id = UUID()
    var name: String
    var amount: Double?
    var isSelected: Bool = true
    var matchedEntry: LogoEntry?  // If matched from database
    var detectedItemType: ItemType = .subscription  // Bill vs Subscription classification
    var detectedCategory: ItemCategory? = nil  // Auto-detected category for bills
}

// MARK: - Subscription Model (Unified for Subscriptions and Bills)
struct Subscription: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var itemType: ItemType
    var category: ItemCategory
    var cost: Double
    var billingCycle: BillingCycle
    var startDate: Date
    var renewalDate: Date
    var paymentMethod: PaymentMethod
    var autoRenewal: Bool
    var sortOrder: Int
    var isArchived: Bool
    var history: [HistoryEntry]

    init(id: UUID = UUID(), name: String, itemType: ItemType = .subscription, category: ItemCategory = .general, cost: Double, billingCycle: BillingCycle,
         startDate: Date, renewalDate: Date, paymentMethod: PaymentMethod, autoRenewal: Bool, sortOrder: Int = 0, isArchived: Bool = false, history: [HistoryEntry] = []) {
        self.id = id
        self.name = name
        self.itemType = itemType
        self.category = category
        self.cost = cost
        self.billingCycle = billingCycle
        self.startDate = startDate
        self.renewalDate = renewalDate
        self.paymentMethod = paymentMethod
        self.autoRenewal = autoRenewal
        self.sortOrder = sortOrder
        self.isArchived = isArchived
        self.history = history
    }

    // Custom decoder to handle migration from old data without itemType or history
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        itemType = try container.decodeIfPresent(ItemType.self, forKey: .itemType) ?? .subscription
        category = try container.decode(ItemCategory.self, forKey: .category)
        cost = try container.decode(Double.self, forKey: .cost)
        billingCycle = try container.decode(BillingCycle.self, forKey: .billingCycle)
        startDate = try container.decode(Date.self, forKey: .startDate)
        renewalDate = try container.decode(Date.self, forKey: .renewalDate)
        paymentMethod = try container.decode(PaymentMethod.self, forKey: .paymentMethod)
        autoRenewal = try container.decode(Bool.self, forKey: .autoRenewal)
        sortOrder = try container.decode(Int.self, forKey: .sortOrder)
        isArchived = try container.decode(Bool.self, forKey: .isArchived)
        history = try container.decodeIfPresent([HistoryEntry].self, forKey: .history) ?? []
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, itemType, category, cost, billingCycle, startDate, renewalDate, paymentMethod, autoRenewal, sortOrder, isArchived, history
    }

    // History helper computed properties
    var priceChanges: [HistoryEntry] {
        history.filter { $0.type == .priceChange }.sorted { $0.date > $1.date }
    }

    var charges: [HistoryEntry] {
        history.filter { $0.type == .charge }.sorted { $0.date > $1.date }
    }

    var totalSpent: Double {
        charges.reduce(0) { $0 + $1.amount }
    }

    var monthlyCost: Double {
        switch billingCycle {
        case .weekly: return cost * 4.33  // ~4.33 weeks per month
        case .monthly: return cost
        case .yearly: return cost / 12.0
        }
    }
    var annualCost: Double {
        switch billingCycle {
        case .weekly: return cost * 52
        case .monthly: return cost * 12.0
        case .yearly: return cost
        }
    }
    var daysUntilRenewal: Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let renewal = calendar.startOfDay(for: renewalDate)
        return calendar.dateComponents([.day], from: today, to: renewal).day ?? 0
    }

    // Calculate the next renewal date based on billing cycle
    var nextRenewalDate: Date {
        let calendar = Calendar.current
        switch billingCycle {
        case .weekly:
            return calendar.date(byAdding: .weekOfYear, value: 1, to: renewalDate) ?? renewalDate
        case .monthly:
            return calendar.date(byAdding: .month, value: 1, to: renewalDate) ?? renewalDate
        case .yearly:
            return calendar.date(byAdding: .year, value: 1, to: renewalDate) ?? renewalDate
        }
    }

    func formattedCost(currency: Currency) -> String {
        String(format: "%@%.2f/%@", currency.symbol, cost, billingCycle.shortName)
    }
    func formattedMonthlyCost(currency: Currency) -> String {
        String(format: "%@%.2f/mo", currency.symbol, monthlyCost)
    }

    // Sample history data for testing
    static let sampleNetflixHistory: [HistoryEntry] = [
        HistoryEntry(date: Calendar.current.date(byAdding: .month, value: -3, to: Date())!, type: .charge, amount: 13.99, note: nil),
        HistoryEntry(date: Calendar.current.date(byAdding: .month, value: -2, to: Date())!, type: .priceChange, amount: 15.99, previousAmount: 13.99, note: nil),
        HistoryEntry(date: Calendar.current.date(byAdding: .month, value: -2, to: Date())!, type: .charge, amount: 15.99, note: nil),
        HistoryEntry(date: Calendar.current.date(byAdding: .month, value: -1, to: Date())!, type: .charge, amount: 15.99, note: nil)
    ]

    static let sampleSpotifyHistory: [HistoryEntry] = [
        HistoryEntry(date: Calendar.current.date(byAdding: .month, value: -6, to: Date())!, type: .charge, amount: 9.99, note: nil),
        HistoryEntry(date: Calendar.current.date(byAdding: .month, value: -5, to: Date())!, type: .charge, amount: 9.99, note: nil),
        HistoryEntry(date: Calendar.current.date(byAdding: .month, value: -4, to: Date())!, type: .charge, amount: 9.99, note: nil),
        HistoryEntry(date: Calendar.current.date(byAdding: .month, value: -3, to: Date())!, type: .charge, amount: 9.99, note: nil),
        HistoryEntry(date: Calendar.current.date(byAdding: .month, value: -2, to: Date())!, type: .charge, amount: 9.99, note: nil),
        HistoryEntry(date: Calendar.current.date(byAdding: .month, value: -1, to: Date())!, type: .charge, amount: 9.99, note: nil)
    ]

    static let sampleAdobeHistory: [HistoryEntry] = [
        HistoryEntry(date: Calendar.current.date(byAdding: .month, value: -1, to: Date())!, type: .charge, amount: 49.99, note: nil),
        HistoryEntry(date: Calendar.current.date(byAdding: .day, value: -15, to: Date())!, type: .priceChange, amount: 52.99, previousAmount: 49.99, note: nil)
    ]

    static let sampleData: [Subscription] = [
        Subscription(name: "Netflix", category: .streaming, cost: 15.99, billingCycle: .monthly,
                     startDate: Calendar.current.date(byAdding: .month, value: -3, to: Date())!,
                     renewalDate: Calendar.current.date(byAdding: .day, value: 5, to: Date())!,
                     paymentMethod: .creditCard, autoRenewal: true, history: sampleNetflixHistory),
        Subscription(name: "Spotify", category: .music, cost: 9.99, billingCycle: .monthly,
                     startDate: Calendar.current.date(byAdding: .month, value: -6, to: Date())!,
                     renewalDate: Calendar.current.date(byAdding: .day, value: 12, to: Date())!,
                     paymentMethod: .applePay, autoRenewal: true, history: sampleSpotifyHistory),
        Subscription(name: "Adobe Creative Cloud", category: .techTool, cost: 52.99, billingCycle: .monthly,
                     startDate: Calendar.current.date(byAdding: .month, value: -1, to: Date())!,
                     renewalDate: Calendar.current.date(byAdding: .day, value: 2, to: Date())!,
                     paymentMethod: .creditCard, autoRenewal: true, history: sampleAdobeHistory)
    ]
}

// =============================================================================
// MARK: - SUBSCRIPTION STORE (ViewModel)
// =============================================================================

@MainActor
class SubscriptionStore: ObservableObject {
    @Published var subscriptions: [Subscription] = []
    private let saveKey = "SavedSubscriptions"

    init() { loadSubscriptions() }

    // MARK: - All Items (Subscriptions + Bills)
    var activeItems: [Subscription] { subscriptions.filter { !$0.isArchived } }
    var archivedItems: [Subscription] { subscriptions.filter { $0.isArchived } }

    // MARK: - Subscriptions Only
    var activeSubscriptions: [Subscription] { subscriptions.filter { !$0.isArchived && $0.itemType == .subscription } }
    var archivedSubscriptions: [Subscription] { subscriptions.filter { $0.isArchived && $0.itemType == .subscription } }
    var subscriptionCount: Int { activeSubscriptions.count }

    // MARK: - Bills Only
    var activeBills: [Subscription] { subscriptions.filter { !$0.isArchived && $0.itemType == .bill } }
    var archivedBills: [Subscription] { subscriptions.filter { $0.isArchived && $0.itemType == .bill } }
    var billCount: Int { activeBills.count }

    // MARK: - Cost Calculations (All Items)
    var totalMonthlyCost: Double { activeItems.reduce(0) { $0 + $1.monthlyCost } }
    var totalAnnualCost: Double { activeItems.reduce(0) { $0 + $1.annualCost } }

    // MARK: - Cost Calculations (Subscriptions Only)
    var subscriptionMonthlyCost: Double { activeSubscriptions.reduce(0) { $0 + $1.monthlyCost } }
    var subscriptionAnnualCost: Double { activeSubscriptions.reduce(0) { $0 + $1.annualCost } }

    // MARK: - Cost Calculations (Bills Only)
    var billMonthlyCost: Double { activeBills.reduce(0) { $0 + $1.monthlyCost } }
    var billAnnualCost: Double { activeBills.reduce(0) { $0 + $1.annualCost } }

    func formattedTotalMonthlyCost(currency: Currency) -> String {
        String(format: "%@%.2f", currency.symbol, totalMonthlyCost)
    }
    func formattedTotalAnnualCost(currency: Currency) -> String {
        String(format: "%@%.2f", currency.symbol, totalAnnualCost)
    }
    func formattedSubscriptionMonthlyCost(currency: Currency) -> String {
        String(format: "%@%.2f", currency.symbol, subscriptionMonthlyCost)
    }
    func formattedSubscriptionAnnualCost(currency: Currency) -> String {
        String(format: "%@%.2f", currency.symbol, subscriptionAnnualCost)
    }
    func formattedBillMonthlyCost(currency: Currency) -> String {
        String(format: "%@%.2f", currency.symbol, billMonthlyCost)
    }
    func formattedBillAnnualCost(currency: Currency) -> String {
        String(format: "%@%.2f", currency.symbol, billAnnualCost)
    }

    // Show all active items in Payments tab (both subs and bills)
    var upcomingRenewals: [Subscription] {
        activeItems.filter { $0.daysUntilRenewal >= 0 }.sorted { $0.renewalDate < $1.renewalDate }
    }
    // Active items sorted by order, then archived at the bottom
    var sortedByOrder: [Subscription] {
        let active = activeItems.sorted { $0.sortOrder < $1.sortOrder }
        let archived = archivedItems.sorted { $0.sortOrder < $1.sortOrder }
        return active + archived
    }
    // Subscriptions sorted by order
    var sortedSubscriptions: [Subscription] {
        let active = activeSubscriptions.sorted { $0.sortOrder < $1.sortOrder }
        let archived = archivedSubscriptions.sorted { $0.sortOrder < $1.sortOrder }
        return active + archived
    }
    // Bills sorted by order
    var sortedBills: [Subscription] {
        let active = activeBills.sorted { $0.sortOrder < $1.sortOrder }
        let archived = archivedBills.sorted { $0.sortOrder < $1.sortOrder }
        return active + archived
    }

    func add(_ subscription: Subscription) {
        var newSub = subscription
        newSub.sortOrder = (subscriptions.map { $0.sortOrder }.max() ?? -1) + 1
        subscriptions.append(newSub)
        saveSubscriptions()
        NotificationManager.shared.scheduleNotifications(for: newSub)
    }
    func update(_ subscription: Subscription) {
        if let index = subscriptions.firstIndex(where: { $0.id == subscription.id }) {
            let oldSubscription = subscriptions[index]
            var updatedSubscription = subscription

            // Track price change if cost changed
            if oldSubscription.cost != subscription.cost {
                let priceChangeEntry = HistoryEntry(
                    date: Date(),
                    type: .priceChange,
                    amount: subscription.cost,
                    previousAmount: oldSubscription.cost,
                    note: nil
                )
                updatedSubscription.history.append(priceChangeEntry)
            }

            subscriptions[index] = updatedSubscription
            saveSubscriptions()
            NotificationManager.shared.scheduleNotifications(for: updatedSubscription)
        }
    }

    // Record a charge for a subscription
    func recordCharge(for id: UUID, amount: Double, date: Date = Date(), note: String? = nil) {
        if let index = subscriptions.firstIndex(where: { $0.id == id }) {
            let chargeEntry = HistoryEntry(
                date: date,
                type: .charge,
                amount: amount,
                previousAmount: nil,
                note: note
            )
            subscriptions[index].history.append(chargeEntry)
            saveSubscriptions()
        }
    }

    // Check and record charges for subscriptions whose renewal date has passed
    func processPassedRenewals() {
        let today = Calendar.current.startOfDay(for: Date())

        for index in subscriptions.indices {
            guard !subscriptions[index].isArchived else { continue }

            let renewalDate = Calendar.current.startOfDay(for: subscriptions[index].renewalDate)

            // If renewal date has passed or is today
            if renewalDate <= today {
                // Check if we already recorded a charge for this date
                let alreadyRecorded = subscriptions[index].history.contains { entry in
                    entry.type == .charge &&
                    Calendar.current.isDate(entry.date, inSameDayAs: subscriptions[index].renewalDate)
                }

                if !alreadyRecorded {
                    // Record the charge
                    let chargeEntry = HistoryEntry(
                        date: subscriptions[index].renewalDate,
                        type: .charge,
                        amount: subscriptions[index].cost,
                        previousAmount: nil,
                        note: "Auto-recorded"
                    )
                    subscriptions[index].history.append(chargeEntry)

                    // Advance renewal date to next cycle
                    subscriptions[index].renewalDate = subscriptions[index].nextRenewalDate
                }
            }
        }
        saveSubscriptions()
    }

    // Archive a subscription (soft delete)
    func archive(id: UUID) {
        if let index = subscriptions.firstIndex(where: { $0.id == id }) {
            subscriptions[index].isArchived = true
            NotificationManager.shared.cancelNotifications(for: id)
            saveSubscriptions()
        }
    }

    // Reactivate an archived subscription
    func reactivate(id: UUID) {
        if let index = subscriptions.firstIndex(where: { $0.id == id }) {
            subscriptions[index].isArchived = false
            NotificationManager.shared.scheduleNotifications(for: subscriptions[index])
            saveSubscriptions()
        }
    }

    // Permanently delete a subscription
    func permanentDelete(id: UUID) {
        NotificationManager.shared.cancelNotifications(for: id)
        subscriptions.removeAll { $0.id == id }
        saveSubscriptions()
    }

    func delete(id: UUID) {
        NotificationManager.shared.cancelNotifications(for: id)
        subscriptions.removeAll { $0.id == id }
        saveSubscriptions()
    }
    func delete(at offsets: IndexSet) {
        for index in offsets {
            NotificationManager.shared.cancelNotifications(for: subscriptions[index].id)
        }
        subscriptions.remove(atOffsets: offsets)
        saveSubscriptions()
    }

    func move(fromOffsets source: IndexSet, toOffset destination: Int) {
        var sorted = sortedByOrder
        sorted.move(fromOffsets: source, toOffset: destination)
        // Reassign sort orders based on new positions
        for (index, sub) in sorted.enumerated() {
            if let originalIndex = subscriptions.firstIndex(where: { $0.id == sub.id }) {
                subscriptions[originalIndex].sortOrder = index
            }
        }
        saveSubscriptions()
    }

    // Move active subscriptions only (for drag and drop)
    func moveActive(fromIndex: Int, toIndex: Int) {
        var activeOnly = activeSubscriptions.sorted { $0.sortOrder < $1.sortOrder }
        let movingItem = activeOnly.remove(at: fromIndex)
        activeOnly.insert(movingItem, at: toIndex > fromIndex ? toIndex : toIndex)

        // Reassign sort orders for active subscriptions only
        for (index, sub) in activeOnly.enumerated() {
            if let originalIndex = subscriptions.firstIndex(where: { $0.id == sub.id }) {
                subscriptions[originalIndex].sortOrder = index
            }
        }
        saveSubscriptions()
    }

    // Move active bills only (for drag and drop)
    func moveBills(fromIndex: Int, toIndex: Int) {
        var activeOnly = activeBills.sorted { $0.sortOrder < $1.sortOrder }
        let movingItem = activeOnly.remove(at: fromIndex)
        activeOnly.insert(movingItem, at: toIndex > fromIndex ? toIndex : toIndex)

        // Reassign sort orders for active bills only
        for (index, bill) in activeOnly.enumerated() {
            if let originalIndex = subscriptions.firstIndex(where: { $0.id == bill.id }) {
                subscriptions[originalIndex].sortOrder = index
            }
        }
        saveSubscriptions()
    }

    private func saveSubscriptions() {
        if let data = try? JSONEncoder().encode(subscriptions) {
            UserDefaults.standard.set(data, forKey: saveKey)
        }
    }
    private func loadSubscriptions() {
        guard let data = UserDefaults.standard.data(forKey: saveKey) else {
            subscriptions = Subscription.sampleData
            return
        }
        subscriptions = (try? JSONDecoder().decode([Subscription].self, from: data)) ?? []
    }
    func resetToSampleData() {
        subscriptions = Subscription.sampleData
        saveSubscriptions()
    }
    func clearAll() {
        subscriptions = []
        saveSubscriptions()
        NotificationManager.shared.cancelAllNotifications()
    }
}

// =============================================================================
// MARK: - IN-APP PURCHASE MANAGER
// =============================================================================

@MainActor
class IAPManager: ObservableObject {
    static let shared = IAPManager()

    // Product ID for the unlock - create this in App Store Connect
    static let unlimitedProductId = "com.wbi.subscriptionkiller.unlimited"
    static let freeItemLimit = 5

    @Published var isPremium: Bool = false
    @Published var unlimitedProduct: Product?
    @Published var purchaseInProgress: Bool = false

    private let premiumKey = "isPremiumUnlocked"

    private init() {
        // Load cached premium status
        isPremium = UserDefaults.standard.bool(forKey: premiumKey)

        // Start listening for transactions and load products
        Task {
            await listenForTransactions()
            await loadProducts()
            await verifyPurchases()
        }
    }

    // MARK: - Load Products
    func loadProducts() async {
        do {
            print("IAPManager: Loading product with ID: \(Self.unlimitedProductId)")
            let products = try await Product.products(for: [Self.unlimitedProductId])
            unlimitedProduct = products.first
            if let product = unlimitedProduct {
                print("IAPManager: Loaded product: \(product.displayName) - \(product.displayPrice)")
            } else {
                print("IAPManager: No product found for ID: \(Self.unlimitedProductId)")
            }
        } catch {
            print("IAPManager: Failed to load products - \(error.localizedDescription)")
            print("IAPManager: Full error - \(error)")
        }
    }

    // MARK: - Purchase
    func purchase() async -> Bool {
        guard let product = unlimitedProduct else {
            print("IAPManager: No product available - cannot purchase")
            return false
        }

        print("IAPManager: Starting purchase for \(product.id)")

        purchaseInProgress = true
        defer { purchaseInProgress = false }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                switch verification {
                case .verified(let transaction):
                    await transaction.finish()
                    setPremium(true)
                    return true
                case .unverified:
                    print("IAPManager: Purchase unverified")
                    return false
                }
            case .userCancelled:
                return false
            case .pending:
                return false
            @unknown default:
                return false
            }
        } catch {
            print("IAPManager: Purchase failed - \(error.localizedDescription)")
            return false
        }
    }

    // MARK: - Restore Purchases
    func restorePurchases() async -> Bool {
        do {
            try await AppStore.sync()
            await verifyPurchases()
            return isPremium
        } catch {
            print("IAPManager: Restore failed - \(error.localizedDescription)")
            return false
        }
    }

    // MARK: - Verify Purchases
    private func verifyPurchases() async {
        // Check for the unlimited unlock (non-consumable)
        for await result in Transaction.currentEntitlements {
            switch result {
            case .verified(let transaction):
                if transaction.productID == Self.unlimitedProductId {
                    setPremium(true)
                    return
                }
            case .unverified:
                continue
            }
        }
    }

    // MARK: - Listen for Transactions
    private func listenForTransactions() async {
        for await result in Transaction.updates {
            switch result {
            case .verified(let transaction):
                if transaction.productID == Self.unlimitedProductId {
                    await transaction.finish()
                    setPremium(true)
                }
            case .unverified:
                continue
            }
        }
    }

    // MARK: - Set Premium Status
    private func setPremium(_ value: Bool) {
        isPremium = value
        UserDefaults.standard.set(value, forKey: premiumKey)
    }

    // MARK: - Check if user can add more items
    func canAddItem(currentCount: Int) -> Bool {
        return isPremium || currentCount < Self.freeItemLimit
    }
}

// =============================================================================
// MARK: - IMPORT MANAGER (Cloudless Import)
// =============================================================================

class ImportManager: ObservableObject {
    @Published var detectedSubscriptions: [DetectedSubscription] = []
    @Published var isProcessing = false
    @Published var processingStatus = ""
    @Published var rawOCRText = ""  // Raw OCR output for debugging

    // Known service names from logo database for matching
    private var knownServices: [String] = []

    init() {
        loadKnownServices()
    }

    private func loadKnownServices() {
        knownServices = LogoManager.shared.getAllServiceNames()
    }

    // Process images (screenshots or scanned documents)
    func processImages(_ images: [UIImage]) async {
        await MainActor.run {
            isProcessing = true
            processingStatus = "Analyzing images..."
            detectedSubscriptions = []
            rawOCRText = ""
        }

        var allText: [String] = []
        for (index, image) in images.enumerated() {
            await MainActor.run { processingStatus = "Scanning image \(index + 1) of \(images.count)..." }
            if let text = await extractText(from: image) {
                allText.append(text)
            }
        }

        let combined = allText.joined(separator: "\n---PAGE BREAK---\n")

        await MainActor.run {
            rawOCRText = combined
            processingStatus = "Detecting subscriptions..."
        }

        let detected = await analyzeText(combined)

        await MainActor.run {
            detectedSubscriptions = detected
            isProcessing = false
            processingStatus = ""
        }
    }

    // Extract text using Vision OCR
    private func extractText(from image: UIImage) async -> String? {
        guard let cgImage = image.cgImage else { return nil }

        return await withCheckedContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                guard let observations = request.results as? [VNRecognizedTextObservation] else {
                    continuation.resume(returning: nil)
                    return
                }
                let text = observations.compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n")
                continuation.resume(returning: text)
            }
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            try? handler.perform([request])
        }
    }

    // MARK: - OCR Text Analysis (Unified for all image-based imports)

    // Analyze OCR text from screenshots, scanned documents, or bank statement photos.
    // Instead of trying to parse OCR into structured transactions (unreliable due to
    // column layout, balance vs charge ambiguity, and bank format variation), we treat
    // OCR text as a bag of merchant names + nearby amounts.
    //
    // Four detection strategies run in order:
    //   1. Logo database scan (300+ known services)
    //   2. Bank alias patterns (messy bank descriptions like "AMZAmazon Prime")
    //   3. Bill keyword detection (mortgage, rent, insurance, etc.)
    //   4. Keyword-labeled detection ("Canva Subscription" -> extract "Canva")
    //
    // Philosophy: err on the side of showing a match. User can dismiss extras.
    private func analyzeText(_ text: String) async -> [DetectedSubscription] {
        var detected: [DetectedSubscription] = []
        var foundNames = Set<String>()  // Lowercase names we've already added

        let lines = text.components(separatedBy: .newlines)
        let allText = text.lowercased()

        // Strategy 1: Scan against full logo database (300+ known subscription services)
        // This is the primary detection method — if "Netflix" appears anywhere in the OCR
        // text, we flag it. Works for single screenshots AND multi-page statements.
        for serviceName in knownServices {
            let serviceNameLower = serviceName.lowercased()
            guard !foundNames.contains(serviceNameLower) else { continue }

            if allText.contains(serviceNameLower) {
                foundNames.insert(serviceNameLower)
                let entry = LogoManager.shared.searchServices(matching: serviceName, limit: 1).first
                let amount = findBestAmount(for: serviceNameLower, in: lines)
                let finalName = entry?.name ?? serviceName.capitalized

                // Classify as bill vs subscription
                let (itemType, category) = classifyRecurringItem(key: serviceNameLower, amount: amount ?? 0)

                detected.append(DetectedSubscription(
                    name: finalName,
                    amount: amount,
                    matchedEntry: entry,
                    detectedItemType: itemType,
                    detectedCategory: category
                ))
            }
        }

        // Strategy 2: Bank alias patterns for messy bank descriptions
        // Catches things like "AMZAmazon Prime Member", "APPLE.COM/BILL - TV+", etc.
        // that don't directly match a logo database entry name
        let bankAliasPatterns: [(pattern: String, searchTerm: String, itemType: ItemType, category: ItemCategory?)] = [
            ("amzamazon prime", "Amazon Prime", .subscription, nil),
            ("amz*prime", "Amazon Prime", .subscription, nil),
            ("prime member", "Amazon Prime", .subscription, nil),
            ("apple.com/bill - tv", "Apple TV+", .subscription, .streaming),
            ("apple.com/bill - icloud", "iCloud+", .subscription, nil),
            ("apple.com/bill", "Apple", .subscription, nil),
            ("hbo max", "Max", .subscription, .streaming),
            ("max.com", "Max", .subscription, .streaming),
            ("office 365", "Microsoft 365", .subscription, .techTool),
            ("disneyplus", "Disney+", .subscription, .streaming),
            ("yt premium", "YouTube Premium", .subscription, .streaming),
            ("planet fitness", "Planet Fitness", .subscription, .gymFees),
        ]

        for (pattern, searchTerm, itemType, category) in bankAliasPatterns {
            let searchTermLower = searchTerm.lowercased()
            guard !foundNames.contains(searchTermLower) else { continue }

            if allText.contains(pattern) {
                foundNames.insert(searchTermLower)
                let entry = LogoManager.shared.searchServices(matching: searchTerm, limit: 1).first
                let amount = findBestAmount(for: pattern, in: lines)

                detected.append(DetectedSubscription(
                    name: entry?.name ?? searchTerm,
                    amount: amount,
                    matchedEntry: entry,
                    detectedItemType: itemType,
                    detectedCategory: category
                ))
            }
        }

        // Strategy 3: Bill keyword detection
        // Catches recurring bills that aren't in the logo database:
        // mortgage payments, rent, utilities, insurance, etc.
        let billPatterns: [(pattern: String, name: String, category: ItemCategory)] = [
            ("mortgage", "Mortgage", .mortgage),
            ("zelle.*rent", "Rent (Zelle)", .rent),
            ("rent payment", "Rent Payment", .rent),
            ("electric", "Electric Bill", .electric),
            ("water.*utility", "Water Bill", .water),
            ("comcast", "Comcast", .internet),
            ("spectrum", "Spectrum", .internet),
            ("xfinity", "Xfinity", .internet),
            ("state farm", "State Farm Insurance", .insurance),
            ("allstate", "Allstate Insurance", .insurance),
            ("geico", "GEICO Insurance", .autoInsurance),
            ("progressive", "Progressive Insurance", .autoInsurance),
        ]

        for (pattern, name, category) in billPatterns {
            let nameLower = name.lowercased()
            guard !foundNames.contains(nameLower) else { continue }

            // Use regex for patterns with wildcards, simple contains for others
            let matched: Bool
            if pattern.contains(".*") {
                if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) {
                    matched = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) != nil
                } else {
                    matched = false
                }
            } else {
                matched = allText.contains(pattern)
            }

            if matched {
                foundNames.insert(nameLower)
                let amount = findBestAmount(for: pattern.replacingOccurrences(of: ".*", with: " "), in: lines)

                detected.append(DetectedSubscription(
                    name: name,
                    amount: amount,
                    detectedItemType: .bill,
                    detectedCategory: category
                ))
            }
        }

        // Strategy 4: Keyword-labeled subscription detection
        // The OCR text literally says "Trello Subscription" or "Canva Subscription" —
        // extract the merchant name from any line containing subscription/recurring keywords.
        // This catches services NOT in our logo database. The bank is telling us it's a sub.
        let subscriptionKeywords = ["subscription", "recurring", "monthly plan", "annual plan",
                                     "yearly plan", "auto-renew", "auto renew", "membership"]

        // Strategy 4b: Bill payment keyword detection
        // Lines containing "bill payment", "payment to", "autopay", "auto pay" etc.
        // indicate recurring bills — classify as .bill instead of .subscription
        let billPaymentKeywords = ["bill payment", "payment to", "autopay", "auto pay",
                                    "bill pay", "utility payment", "insurance payment",
                                    "mortgage payment", "loan payment", "rent payment"]

        // Combine both keyword sets with their classification
        struct KeywordMatch {
            let keyword: String
            let isBill: Bool
        }
        let allKeywordMatches: [KeywordMatch] = subscriptionKeywords.map { KeywordMatch(keyword: $0, isBill: false) }
            + billPaymentKeywords.map { KeywordMatch(keyword: $0, isBill: true) }

        for line in lines {
            let lineLower = line.lowercased().trimmingCharacters(in: .whitespaces)
            guard lineLower.count >= 5 else { continue }

            for kwMatch in allKeywordMatches {
                let keyword = kwMatch.keyword
                guard lineLower.contains(keyword) else { continue }

                // Extract the merchant name: everything before the keyword
                // e.g. "Canva Subscription" -> "Canva"
                // e.g. "Trello Subscription" -> "Trello"
                // e.g. "Monthly Plan - Figma" -> "Figma" (keyword at start, name after)
                // e.g. "Payment To Duke Energy" -> "Duke Energy"
                var merchantName = ""

                if let keywordRange = lineLower.range(of: keyword) {
                    let beforeKeyword = String(line[line.startIndex..<keywordRange.lowerBound])
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                        .trimmingCharacters(in: CharacterSet(charactersIn: "-–—:•"))
                        .trimmingCharacters(in: .whitespaces)

                    let afterKeyword = String(line[keywordRange.upperBound..<line.endIndex])
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                        .trimmingCharacters(in: CharacterSet(charactersIn: "-–—:•"))
                        .trimmingCharacters(in: .whitespaces)

                    // For bill keywords like "payment to", prefer text AFTER the keyword
                    // ("Payment To Duke Energy" -> "Duke Energy")
                    // For subscription keywords, prefer text BEFORE ("Canva Subscription" -> "Canva")
                    if kwMatch.isBill {
                        if afterKeyword.count >= 2 && !isGenericWord(afterKeyword) {
                            merchantName = afterKeyword
                        } else if beforeKeyword.count >= 2 && !isGenericWord(beforeKeyword) {
                            merchantName = beforeKeyword
                        }
                    } else {
                        if beforeKeyword.count >= 2 && !isGenericWord(beforeKeyword) {
                            merchantName = beforeKeyword
                        } else if afterKeyword.count >= 2 && !isGenericWord(afterKeyword) {
                            merchantName = afterKeyword
                        }
                    }
                }

                guard !merchantName.isEmpty else { continue }

                // Clean up: remove trailing amounts, dates, or noise from the merchant name
                // "Canva $12.99" -> "Canva"
                if let amountRange = merchantName.range(of: #"\s*-?\$[\d,]+\.?\d*.*$"#, options: .regularExpression) {
                    merchantName = String(merchantName[merchantName.startIndex..<amountRange.lowerBound])
                        .trimmingCharacters(in: .whitespaces)
                }
                // Remove trailing dates "Canva 01/15" -> "Canva"
                if let dateRange = merchantName.range(of: #"\s*\d{1,2}/\d{1,2}.*$"#, options: .regularExpression) {
                    merchantName = String(merchantName[merchantName.startIndex..<dateRange.lowerBound])
                        .trimmingCharacters(in: .whitespaces)
                }

                guard merchantName.count >= 2 else { continue }

                let merchantLower = merchantName.lowercased()

                // Skip if we already detected this service via earlier strategies
                guard !foundNames.contains(merchantLower) else { continue }
                // Also check if any already-found name contains this or vice versa
                let alreadyFound = foundNames.contains(where: { existing in
                    existing.contains(merchantLower) || merchantLower.contains(existing)
                })
                guard !alreadyFound else { continue }

                foundNames.insert(merchantLower)

                // Try to match against logo database for a clean name and icon
                let entry = LogoManager.shared.searchServices(matching: merchantName, limit: 1).first
                let amount = findBestAmount(for: merchantLower, in: lines)

                // If logo DB has a match, verify it's reasonable
                let finalName: String
                let finalEntry: LogoEntry?
                if let entry = entry, entry.name.lowercased().contains(merchantLower) || merchantLower.contains(entry.name.lowercased()) {
                    finalName = entry.name
                    finalEntry = entry
                } else {
                    // Use the raw name from OCR, title-cased
                    finalName = merchantName.split(separator: " ").map { word in
                        let w = String(word)
                        return w.prefix(1).uppercased() + w.dropFirst()
                    }.joined(separator: " ")
                    finalEntry = nil
                }

                // Classify: bill keywords → .bill, subscription keywords → .subscription
                // Also run through classifyRecurringItemFromText for smarter categorization
                let detectedType: ItemType
                let detectedCategory: ItemCategory?
                if kwMatch.isBill {
                    // Use keyword context + name to pick category
                    let combined = (lineLower + " " + merchantLower)
                    if combined.contains("mortgage") { detectedType = .bill; detectedCategory = .mortgage }
                    else if combined.contains("rent") { detectedType = .bill; detectedCategory = .rent }
                    else if combined.contains("electric") || combined.contains("power") || combined.contains("energy") { detectedType = .bill; detectedCategory = .electric }
                    else if combined.contains("water") { detectedType = .bill; detectedCategory = .water }
                    else if combined.contains("gas") && (combined.contains("utility") || combined.contains("natural")) { detectedType = .bill; detectedCategory = .gas }
                    else if combined.contains("internet") || combined.contains("comcast") || combined.contains("spectrum") || combined.contains("att") || combined.contains("verizon") { detectedType = .bill; detectedCategory = .internet }
                    else if combined.contains("insurance") { detectedType = .bill; detectedCategory = .insurance }
                    else if combined.contains("car") || combined.contains("auto loan") { detectedType = .bill; detectedCategory = .carPayment }
                    else if combined.contains("loan") || combined.contains("student") { detectedType = .bill; detectedCategory = .loanPayment }
                    else { detectedType = .bill; detectedCategory = .general }
                } else {
                    detectedType = .subscription
                    detectedCategory = nil
                }

                detected.append(DetectedSubscription(
                    name: finalName,
                    amount: amount,
                    matchedEntry: finalEntry,
                    detectedItemType: detectedType,
                    detectedCategory: detectedCategory
                ))

                break  // Only match one keyword per line
            }
        }

        // Strategy 5: OCR Frequency Pass — lightweight recurring merchant detection
        // If the same merchant name appears 2+ times in OCR text with consistent amounts,
        // flag it as recurring even if it's not in our logo database.
        // This catches local/niche services the DB doesn't know about.
        // Uses a simplified version of the CSV frequency detection logic.
        let ocrFrequencyThreshold = 2
        var wordGroups: [String: [Double]] = [:]  // normalized name → [amounts found]

        // Build word occurrence map: look for lines that contain dollar amounts
        for line in lines {
            let lineLower = line.lowercased().trimmingCharacters(in: .whitespaces)
            guard lineLower.count >= 5 else { continue }

            // Extract any dollar amounts from this line
            let amountRegexFreq = try! NSRegularExpression(pattern: #"\$?([\d,]+\.\d{2})\b"#)
            let nsRange = NSRange(line.startIndex..., in: line)
            let amountMatches = amountRegexFreq.matches(in: line, range: nsRange)
            var lineAmounts: [Double] = []
            for match in amountMatches {
                if let numRange = Range(match.range(at: 1), in: line) {
                    let numStr = String(line[numRange]).replacingOccurrences(of: ",", with: "")
                    if let val = Double(numStr), val > 0.50 && val < 10000 {
                        lineAmounts.append(val)
                    }
                }
            }

            // Extract a candidate merchant name: strip amounts, dates, and common prefixes
            var candidate = lineLower
            // Remove dollar amounts
            if let regex = try? NSRegularExpression(pattern: #"-?\$?[\d,]+\.\d{2}"#) {
                candidate = regex.stringByReplacingMatches(in: candidate, range: NSRange(candidate.startIndex..., in: candidate), withTemplate: "")
            }
            // Remove dates (MM/DD, MM/DD/YYYY)
            if let regex = try? NSRegularExpression(pattern: #"\d{1,2}/\d{1,2}(/\d{2,4})?"#) {
                candidate = regex.stringByReplacingMatches(in: candidate, range: NSRange(candidate.startIndex..., in: candidate), withTemplate: "")
            }
            // Remove common prefixes like "debit", "credit", "pos", "ach"
            let prefixStrip = ["debit", "credit", "pos purchase", "pos ", "ach ", "online ", "recurring ", "eft "]
            for prefix in prefixStrip {
                if candidate.hasPrefix(prefix) {
                    candidate = String(candidate.dropFirst(prefix.count))
                }
            }
            candidate = candidate.trimmingCharacters(in: .whitespacesAndNewlines)
            // Collapse whitespace
            while candidate.contains("  ") { candidate = candidate.replacingOccurrences(of: "  ", with: " ") }

            guard candidate.count >= 3 else { continue }
            // Skip if it's just numbers or noise
            let alphaCount = candidate.filter { $0.isLetter }.count
            guard alphaCount >= 3 else { continue }

            // Use the smallest amount as the likely charge (not balance)
            let bestAmount = lineAmounts.sorted().first ?? 0

            wordGroups[candidate, default: []].append(bestAmount)
        }

        // Now find candidates that appear 2+ times with consistent amounts
        for (candidate, amounts) in wordGroups {
            guard amounts.count >= ocrFrequencyThreshold else { continue }

            // Filter out zero amounts
            let nonZeroAmounts = amounts.filter { $0 > 0 }
            guard !nonZeroAmounts.isEmpty else { continue }

            // Check amount consistency (CV < 15% — slightly more lenient for OCR noise)
            let avg = nonZeroAmounts.reduce(0, +) / Double(nonZeroAmounts.count)
            guard avg > 1.0 else { continue }  // Skip trivially small amounts

            if nonZeroAmounts.count > 1 {
                let variance = nonZeroAmounts.map { ($0 - avg) * ($0 - avg) }.reduce(0, +) / Double(nonZeroAmounts.count - 1)
                let cv = sqrt(variance) / avg
                guard cv < 0.15 else { continue }
            }

            // Skip noise keywords
            let candidateLower = candidate.lowercased()
            let ocrNoiseKeywords = ["balance", "total", "available", "pending", "posted",
                                     "withdrawal", "deposit", "transfer", "check", "fee",
                                     "interest", "dividend", "atm", "cash", "opening",
                                     "closing", "previous", "statement", "page", "account"]
            let isNoise = ocrNoiseKeywords.contains(where: { candidateLower.contains($0) })
            guard !isNoise else { continue }

            // Skip if already found by earlier strategies
            let alreadyFound = foundNames.contains(where: { existing in
                existing.contains(candidateLower) || candidateLower.contains(existing)
            })
            guard !alreadyFound else { continue }

            foundNames.insert(candidateLower)

            // Try logo DB for clean name
            let entry = LogoManager.shared.searchServices(matching: candidate, limit: 1).first
            let finalName: String
            let finalEntry: LogoEntry?
            if let entry = entry, entry.name.lowercased().contains(candidateLower) || candidateLower.contains(entry.name.lowercased()) {
                finalName = entry.name
                finalEntry = entry
            } else {
                finalName = candidate.split(separator: " ").map { word in
                    let w = String(word)
                    return w.prefix(1).uppercased() + w.dropFirst()
                }.joined(separator: " ")
                finalEntry = nil
            }

            let mostCommonAmount = nonZeroAmounts.sorted().first  // Smallest = likely charge
            let (itemType, category) = classifyRecurringItem(key: candidateLower, amount: mostCommonAmount ?? 0)

            detected.append(DetectedSubscription(
                name: finalName,
                amount: mostCommonAmount,
                matchedEntry: finalEntry,
                detectedItemType: itemType,
                detectedCategory: category
            ))
        }

        // Sort: bills first, then subs alphabetically
        detected.sort { a, b in
            if a.detectedItemType != b.detectedItemType {
                return a.detectedItemType == .bill
            }
            return a.name < b.name
        }

        return detected
    }

    // Check if a word is too generic to be a merchant name
    private func isGenericWord(_ word: String) -> Bool {
        let generic = ["the", "a", "an", "your", "my", "our", "new", "free", "paid",
                       "total", "amount", "payment", "charge", "fee", "cost", "price",
                       "bill", "invoice", "receipt", "order", "purchase", "transaction",
                       "card", "account", "balance", "pending", "posted", "debit", "credit",
                       "online", "digital", "automatic", "auto", "service", "services",
                       "monthly", "annual", "yearly", "weekly", "daily",
                       "bill payment", "internet transfer"]
        return generic.contains(word.lowercased())
    }

    // Find the best dollar amount near a merchant name in OCR text.
    // Looks for the amount on the same line as the merchant, preferring smaller
    // "charge-sized" amounts over large "balance-sized" amounts.
    // If the merchant appears on multiple lines, picks the most common amount.
    private func findBestAmount(for searchTerm: String, in lines: [String]) -> Double? {
        let amountRegex = try! NSRegularExpression(pattern: #"-?\$?([\d,]+\.\d{2})\b"#)
        var candidateAmounts: [Double] = []

        for (index, line) in lines.enumerated() {
            let lineLower = line.lowercased()
            guard lineLower.contains(searchTerm) else { continue }

            // Look for amounts on this line and adjacent lines (OCR may split them)
            let searchLines = [
                index > 0 ? lines[index - 1] : "",
                line,
                index < lines.count - 1 ? lines[index + 1] : ""
            ]

            for searchLine in searchLines {
                let nsRange = NSRange(searchLine.startIndex..., in: searchLine)
                let matches = amountRegex.matches(in: searchLine, range: nsRange)
                for match in matches {
                    if let numRange = Range(match.range(at: 1), in: searchLine) {
                        let numStr = String(searchLine[numRange]).replacingOccurrences(of: ",", with: "")
                        if let val = Double(numStr), val > 0.01 {
                            candidateAmounts.append(val)
                        }
                    }
                }
            }
        }

        guard !candidateAmounts.isEmpty else { return nil }

        // Prefer the smallest amount that looks like a charge (not a balance).
        // Balances are typically large numbers (thousands), charges are smaller.
        // If all amounts are similar, take the most common one.
        // Sort ascending and take the smallest — this favors the charge over the balance.
        // Example: line has "$19.99" and "$2,760.47" — we want $19.99
        let sorted = candidateAmounts.sorted()

        // If there are multiple occurrences of the merchant, find the most common amount
        if sorted.count >= 2 {
            // Group by rounded amount (handles slight OCR variations)
            var amountCounts: [Int: (amount: Double, count: Int)] = [:]
            for amount in sorted {
                let key = Int(amount * 100)  // Round to cents
                if let existing = amountCounts[key] {
                    amountCounts[key] = (amount: existing.amount, count: existing.count + 1)
                } else {
                    amountCounts[key] = (amount: amount, count: 1)
                }
            }
            // Return the most common amount, ties broken by smallest
            let best = amountCounts.values.sorted { a, b in
                if a.count != b.count { return a.count > b.count }
                return a.amount < b.amount
            }.first
            return best?.amount
        }

        return sorted.first
    }

    private func isCommonWord(_ word: String) -> Bool {
        let common = ["The", "And", "For", "Your", "From", "With", "This", "That", "Total", "Amount",
                      "Date", "Payment", "Card", "Account", "Balance", "Due", "Monthly", "Annual",
                      "Subscription", "Thank", "You", "Order", "Receipt", "Statement", "Page",
                      "Checking", "Savings", "Summary", "Activity", "Transaction", "Transactions"]
        return common.contains(word)
    }

    // MARK: - Bank Statement CSV Processing (Recurring Transaction Detection)

    // Process CSV file - detects recurring transactions from bank statement data
    func processCSV(_ url: URL) async {
        await MainActor.run {
            isProcessing = true
            processingStatus = "Reading CSV file..."
        }

        guard url.startAccessingSecurityScopedResource() else {
            await MainActor.run { isProcessing = false }
            return
        }
        defer { url.stopAccessingSecurityScopedResource() }

        guard let content = try? String(contentsOf: url, encoding: .utf8) else {
            await MainActor.run { isProcessing = false }
            return
        }

        await MainActor.run { processingStatus = "Analyzing transactions..." }

        // Step 1: Parse all transactions from the bank statement
        let transactions = parseBankStatement(content)

        await MainActor.run { processingStatus = "Detecting recurring charges..." }

        // Step 2: Detect recurring subscriptions and bills
        let detected = detectRecurringTransactions(transactions)

        await MainActor.run {
            detectedSubscriptions = detected
            isProcessing = false
        }
    }

    // Represents a single bank transaction row
    private struct BankTransaction {
        let date: Date
        let description: String
        let amount: Double  // Positive value (absolute)
        let rawDescription: String
    }

    // CSV column mapping — detected from header row
    private struct CSVColumnMap {
        var dateIndex: Int = -1
        var descriptionIndex: Int = -1
        var amountIndex: Int = -1       // Single combined amount column
        var debitIndex: Int = -1        // Separate debit column
        var creditIndex: Int = -1       // Separate credit column
        var headerRowIndex: Int = 0     // Which line is the header (usually 0)

        var isValid: Bool {
            return dateIndex >= 0 && descriptionIndex >= 0 && (amountIndex >= 0 || debitIndex >= 0)
        }
    }

    // Detect CSV column layout from header row
    private func detectCSVColumns(_ content: String) -> CSVColumnMap {
        let lines = content.components(separatedBy: .newlines)
        var map = CSVColumnMap()

        // Try the first few lines as potential header rows (some CSVs have metadata before the header)
        for (lineIndex, line) in lines.prefix(5).enumerated() {
            let fields = parseCSVLine(line).map {
                $0.trimmingCharacters(in: .whitespaces)
                    .trimmingCharacters(in: CharacterSet(charactersIn: "\""))
                    .lowercased()
            }
            guard fields.count >= 2 else { continue }

            var candidateMap = CSVColumnMap()
            candidateMap.headerRowIndex = lineIndex

            for (i, field) in fields.enumerated() {
                // Date column detection
                if candidateMap.dateIndex < 0 {
                    let dateHeaders = ["date", "transaction date", "trans date", "posted date",
                                       "post date", "posting date", "trans. date", "effective date"]
                    if dateHeaders.contains(field) || field.hasSuffix("date") {
                        candidateMap.dateIndex = i
                        continue
                    }
                }

                // Description column detection
                if candidateMap.descriptionIndex < 0 {
                    let descHeaders = ["description", "memo", "payee", "merchant", "name",
                                       "transaction description", "trans description", "details",
                                       "narrative", "particulars", "reference"]
                    if descHeaders.contains(field) || field.contains("description") || field.contains("payee") {
                        candidateMap.descriptionIndex = i
                        continue
                    }
                }

                // Combined amount column detection
                if candidateMap.amountIndex < 0 && candidateMap.debitIndex < 0 {
                    let amountHeaders = ["amount", "transaction amount", "trans amount", "value"]
                    if amountHeaders.contains(field) {
                        candidateMap.amountIndex = i
                        continue
                    }
                }

                // Separate debit/credit columns
                if candidateMap.debitIndex < 0 {
                    let debitHeaders = ["debit", "debit amount", "withdrawals", "withdrawal",
                                        "charges", "money out"]
                    if debitHeaders.contains(field) {
                        candidateMap.debitIndex = i
                        continue
                    }
                }

                if candidateMap.creditIndex < 0 {
                    let creditHeaders = ["credit", "credit amount", "deposits", "deposit",
                                         "money in", "payments"]
                    if creditHeaders.contains(field) {
                        candidateMap.creditIndex = i
                        continue
                    }
                }
            }

            // If we found enough columns, use this mapping
            if candidateMap.isValid {
                return candidateMap
            }
        }

        // Fallback: assume standard Date,Description,Amount format (columns 0,1,2)
        // This handles CSVs with no recognizable headers
        map.dateIndex = 0
        map.descriptionIndex = 1
        map.amountIndex = 2
        map.headerRowIndex = 0

        // Heuristic: check if the first row looks like data (has a date) vs header
        if let firstLine = lines.first {
            let fields = parseCSVLine(firstLine)
            if fields.count >= 3 {
                let firstField = fields[0].trimmingCharacters(in: .whitespaces).trimmingCharacters(in: CharacterSet(charactersIn: "\""))
                // If the first field looks like a date, there's no header row
                if looksLikeDate(firstField) {
                    map.headerRowIndex = -1  // No header, start from line 0
                }
            }
        }

        return map
    }

    // Check if a string looks like a date
    private func looksLikeDate(_ str: String) -> Bool {
        let datePatterns = [
            #"^\d{1,2}/\d{1,2}/\d{2,4}$"#,     // MM/DD/YYYY or M/D/YY
            #"^\d{4}-\d{2}-\d{2}$"#,             // YYYY-MM-DD
            #"^\d{1,2}-\d{1,2}-\d{2,4}$"#,       // MM-DD-YYYY
            #"^\d{1,2}\.\d{1,2}\.\d{2,4}$"#,     // MM.DD.YYYY
        ]
        for pattern in datePatterns {
            if str.range(of: pattern, options: .regularExpression) != nil {
                return true
            }
        }
        return false
    }

    // Try multiple date formats to parse a date string
    private func parseFlexibleDate(_ dateStr: String) -> Date? {
        let formatters: [(String, DateFormatter)] = [
            ("MM/dd/yyyy", { let f = DateFormatter(); f.dateFormat = "MM/dd/yyyy"; return f }()),
            ("M/d/yyyy", { let f = DateFormatter(); f.dateFormat = "M/d/yyyy"; return f }()),
            ("MM/dd/yy", { let f = DateFormatter(); f.dateFormat = "MM/dd/yy"; return f }()),
            ("M/d/yy", { let f = DateFormatter(); f.dateFormat = "M/d/yy"; return f }()),
            ("yyyy-MM-dd", { let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"; return f }()),
            ("MM-dd-yyyy", { let f = DateFormatter(); f.dateFormat = "MM-dd-yyyy"; return f }()),
            ("dd/MM/yyyy", { let f = DateFormatter(); f.dateFormat = "dd/MM/yyyy"; return f }()),
        ]
        let cleaned = dateStr.trimmingCharacters(in: .whitespaces)
            .trimmingCharacters(in: CharacterSet(charactersIn: "\""))
        for (_, formatter) in formatters {
            if let date = formatter.date(from: cleaned) {
                return date
            }
        }
        return nil
    }

    // Parse bank statement CSV into typed transactions — auto-detects column layout
    private func parseBankStatement(_ content: String) -> [BankTransaction] {
        var transactions: [BankTransaction] = []
        let lines = content.components(separatedBy: .newlines)
        let columnMap = detectCSVColumns(content)

        // Determine which lines to process (skip header + any metadata rows above it)
        let startLine = columnMap.headerRowIndex + 1  // +1 to skip the header itself

        for line in lines.dropFirst(max(startLine, 0)) {
            let fields = parseCSVLine(line)
            guard fields.count > max(columnMap.dateIndex, columnMap.descriptionIndex, columnMap.amountIndex, columnMap.debitIndex, columnMap.creditIndex) else { continue }

            // Extract description
            guard columnMap.descriptionIndex >= 0 && columnMap.descriptionIndex < fields.count else { continue }
            let rawDescription = fields[columnMap.descriptionIndex]
                .trimmingCharacters(in: .whitespaces)
                .trimmingCharacters(in: CharacterSet(charactersIn: "\""))
            guard !rawDescription.isEmpty else { continue }

            // Extract amount — handle both single-column and debit/credit split formats
            var amount: Double?
            if columnMap.amountIndex >= 0 && columnMap.amountIndex < fields.count {
                // Single amount column
                let amountStr = fields[columnMap.amountIndex]
                    .trimmingCharacters(in: .whitespaces)
                    .trimmingCharacters(in: CharacterSet(charactersIn: "\""))
                    .replacingOccurrences(of: "$", with: "")
                    .replacingOccurrences(of: ",", with: "")
                    .replacingOccurrences(of: "(", with: "-")  // Accounting format (1234.56) = -1234.56
                    .replacingOccurrences(of: ")", with: "")
                amount = Double(amountStr)
            } else if columnMap.debitIndex >= 0 {
                // Debit/credit split — use debit column (charges), fall back to credit
                if columnMap.debitIndex < fields.count {
                    let debitStr = fields[columnMap.debitIndex]
                        .trimmingCharacters(in: .whitespaces)
                        .trimmingCharacters(in: CharacterSet(charactersIn: "\""))
                        .replacingOccurrences(of: "$", with: "")
                        .replacingOccurrences(of: ",", with: "")
                    if let debitVal = Double(debitStr), debitVal != 0 {
                        amount = debitVal
                    }
                }
                if amount == nil && columnMap.creditIndex >= 0 && columnMap.creditIndex < fields.count {
                    let creditStr = fields[columnMap.creditIndex]
                        .trimmingCharacters(in: .whitespaces)
                        .trimmingCharacters(in: CharacterSet(charactersIn: "\""))
                        .replacingOccurrences(of: "$", with: "")
                        .replacingOccurrences(of: ",", with: "")
                    if let creditVal = Double(creditStr), creditVal != 0 {
                        amount = creditVal
                    }
                }
            }

            guard let finalAmount = amount else { continue }

            // Extract date
            guard columnMap.dateIndex >= 0 && columnMap.dateIndex < fields.count else { continue }
            let dateStr = fields[columnMap.dateIndex]
                .trimmingCharacters(in: .whitespaces)
                .trimmingCharacters(in: CharacterSet(charactersIn: "\""))
            guard let date = parseFlexibleDate(dateStr) else { continue }

            transactions.append(BankTransaction(
                date: date,
                description: rawDescription,
                amount: abs(finalAmount),
                rawDescription: rawDescription
            ))
        }
        return transactions
    }

    // Normalize merchant descriptions to group related transactions
    // e.g. "NETFLIX.COM DIGITAL SUBSCR" -> "netflix"
    // e.g. "AMAZON.COM*3J8KL9" -> "amazon shopping" (tagged as unique-code shopping)
    // e.g. "CHASE MORTGAGE - AUTO-PAY" -> "chase mortgage"
    private func normalizeMerchant(_ description: String) -> (key: String, displayHint: String, isUniqueCodePurchase: Bool) {
        var desc = description.uppercased()

        // Detect unique transaction codes (Amazon orders like *3J8KL9, BLACKFRIDAY, GIFT CARD)
        // These indicate individual purchases, not subscriptions
        let uniqueCodePattern = #"AMAZON\.COM[A-Z0-9*]{3,}"#
        let hasUniqueCode: Bool
        if let regex = try? NSRegularExpression(pattern: uniqueCodePattern),
           regex.firstMatch(in: desc, range: NSRange(desc.startIndex..., in: desc)) != nil {
            hasUniqueCode = true
        } else {
            hasUniqueCode = false
        }

        // Strip common suffixes and noise
        let stripPatterns = [
            #"\s*-?\s*(DIGITAL SUBSCR|SUBSCRIPTION|RECURRING|AUTO-?PAY|AUTOPAY|MB CLUB).*$"#,
            #"\s*-?\s*HELP\.UBER\.COM.*$"#,
            #"\s+\d{6,}$"#,           // Trailing store/reference numbers (6+ digits)
            #"\s+#\d+$"#,             // Store numbers like #552
            #"\s+\d{3,5}$"#,          // Short trailing numbers like 0441, 331
            #"\*[A-Z0-9]+$"#,         // Amazon-style order codes *3J8KL9
            #"[A-Z]{2,}[0-9]{3,}$"#,  // Alphanumeric codes at end like 44921901
            #"\s*-\s*(FEE|CASH|RENT)$"#,  // ATM suffixes but keep RENT hint separately
        ]

        for pattern in stripPatterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) {
                desc = regex.stringByReplacingMatches(in: desc, range: NSRange(desc.startIndex..., in: desc), withTemplate: "")
            }
        }

        // Trim whitespace, trailing punctuation (- / ,), and collapse whitespace
        desc = desc.trimmingCharacters(in: .whitespaces)
        while desc.hasSuffix("-") || desc.hasSuffix("/") || desc.hasSuffix(",") {
            desc = String(desc.dropLast()).trimmingCharacters(in: .whitespaces)
        }
        while desc.contains("  ") {
            desc = desc.replacingOccurrences(of: "  ", with: " ")
        }

        let key = desc.lowercased()
        return (key: key, displayHint: desc, isUniqueCodePurchase: hasUniqueCode)
    }

    // Core detection: group by merchant, filter to recurring-only, classify sub vs bill
    private func detectRecurringTransactions(_ transactions: [BankTransaction]) -> [DetectedSubscription] {
        // Group transactions by normalized merchant key
        var merchantGroups: [String: [(amount: Double, date: Date, raw: String)]] = [:]
        var merchantDisplayHints: [String: String] = [:]
        var uniqueCodeMerchants: Set<String> = []

        for tx in transactions {
            let normalized = normalizeMerchant(tx.description)
            let key = normalized.key

            if normalized.isUniqueCodePurchase {
                uniqueCodeMerchants.insert(key)
            }

            merchantGroups[key, default: []].append((amount: tx.amount, date: tx.date, raw: tx.rawDescription))
            if merchantDisplayHints[key] == nil {
                merchantDisplayHints[key] = normalized.displayHint
            }
        }

        var detected: [DetectedSubscription] = []
        var foundNames = Set<String>()  // Track what we've already detected to avoid duplicates

        // PASS 1: Frequency-based detection (2+ occurrences with consistent amounts)
        for (key, group) in merchantGroups {
            // Rule 1: Must appear at least 2 times to be considered recurring
            guard group.count >= 2 else { continue }

            // Rule 2: Skip merchants flagged as unique-code purchases (Amazon shopping)
            if uniqueCodeMerchants.contains(key) { continue }

            // Rule 3: Amount consistency check
            let amounts = group.map { $0.amount }
            let avgAmount = amounts.reduce(0, +) / Double(amounts.count)
            guard avgAmount > 0.01 else { continue }

            // Coefficient of variation: stddev / mean (using sample stddev for n-1)
            let variance: Double
            if amounts.count > 1 {
                variance = amounts.map { ($0 - avgAmount) * ($0 - avgAmount) }.reduce(0, +) / Double(amounts.count - 1)
            } else {
                variance = 0
            }
            let stddev = sqrt(variance)
            let cv = stddev / avgAmount

            // Allow up to 10% variation (covers small price hikes like Hulu $17.99 -> $18.99)
            // Tighter threshold filters gas stations, rideshare, coffee, etc.
            guard cv < 0.10 else { continue }

            // Rule 4: Skip common non-subscription/non-bill merchants by keyword
            let keyLower = key.lowercased()
            if isNoiseTransaction(keyLower) { continue }

            // Use the most recent transaction's amount as the detected price
            let sortedByDate = group.sorted { $0.date > $1.date }
            let mostRecentAmount = sortedByDate.first?.amount ?? avgAmount

            // Rule 5: Classify as bill vs subscription
            let (itemType, category) = classifyRecurringItem(key: key, amount: mostRecentAmount)

            // Resolve clean display name
            let displayName = resolveDisplayName(key: key, rawDescription: sortedByDate.first?.raw ?? "")
            let entry = LogoManager.shared.searchServices(matching: displayName, limit: 1).first

            let finalName = entry?.name ?? displayName
            foundNames.insert(finalName.lowercased())

            detected.append(DetectedSubscription(
                name: finalName,
                amount: mostRecentAmount,
                matchedEntry: entry,
                detectedItemType: itemType,
                detectedCategory: category
            ))
        }

        // PASS 2: Known-service single-occurrence detection
        // Some subscriptions (e.g. Amazon Prime, Apple TV+) may only appear once in a
        // short statement window. If we can match a transaction to a known subscription
        // service in our database, flag it even with just 1 occurrence.
        for (key, group) in merchantGroups {
            // Only consider single-occurrence merchants not already detected
            guard group.count == 1 else { continue }
            if uniqueCodeMerchants.contains(key) { continue }
            let keyLower = key.lowercased()
            if isNoiseTransaction(keyLower) { continue }

            let raw = group[0].raw
            let amount = group[0].amount

            // Try to match against known subscription services in our database
            if let matchedService = matchKnownSubscription(key: keyLower, rawDescription: raw) {
                let nameLower = matchedService.name.lowercased()
                // Skip if we already found this service via frequency detection
                guard !foundNames.contains(nameLower) else { continue }

                let (itemType, category) = classifyRecurringItem(key: keyLower, amount: amount)
                foundNames.insert(nameLower)

                detected.append(DetectedSubscription(
                    name: matchedService.name,
                    amount: amount,
                    matchedEntry: matchedService,
                    detectedItemType: itemType,
                    detectedCategory: category
                ))
            }
        }

        // Sort: bills first (higher value), then subs alphabetically
        detected.sort { a, b in
            if a.detectedItemType != b.detectedItemType {
                return a.detectedItemType == .bill
            }
            return a.name < b.name
        }

        return detected
    }

    // Check if a transaction key matches noise (non-subscription merchants)
    private func isNoiseTransaction(_ keyLower: String) -> Bool {
        let skipKeywords = [
            // Fast food / restaurants
            "atm withdrawal", "atm", "7-eleven", "taco bell", "chick-fil-a",
            "chipotle", "wholefoods", "whole foods", "walmart", "target",
            "trader joe", "home depot", "texas roadhouse", "starbucks",
            "peet's coffee", "peets coffee", "mcdonald", "wendy", "burger king",
            "panera", "subway", "pizza hut", "domino",
            // Gas stations
            "shell oil", "shell ", "chevron", "exxonmobil", "exxon", "mobil",
            "bp ", "sunoco", "citgo", "valero", "marathon petro",
            // Rideshare / transport
            "uber trip", "uber ", "lyft",
            // Grocery
            "costco", "kroger", "safeway", "publix", "aldi", "heb ",
            // General retail
            "amazon.com", "best buy", "lowes", "lowe's", "ikea", "tj maxx",
            "marshalls", "ross ",
        ]
        return skipKeywords.contains(where: { keyLower.contains($0) })
    }

    // Try to match a single-occurrence transaction against known subscription/bill services.
    // Uses TWO strategies:
    //   1. Bank statement alias patterns (handles messy bank descriptions like "AMZAmazon Prime Member")
    //   2. Full logo database search (300+ services — catches Netflix, Hulu, Adobe, etc.)
    // Philosophy: err on the side of showing a match. User can dismiss; missing one is worse.
    private func matchKnownSubscription(key: String, rawDescription: String) -> LogoEntry? {
        let rawLower = rawDescription.lowercased()
        let keyLower = key.lowercased()

        // Strategy 1: Bank statement alias patterns
        // These handle the messy/abbreviated descriptions banks use that don't directly
        // contain the clean service name our logo database expects
        let bankAliasPatterns: [(pattern: String, searchTerm: String)] = [
            ("amzamazon prime", "Amazon Prime"),
            ("amz*prime", "Amazon Prime"),
            ("prime member", "Amazon Prime"),
            ("apple.com/bill - tv", "Apple TV+"),
            ("apple.com/bill - icloud", "iCloud+"),
            ("apple.com/bill", "Apple"),  // Generic Apple billing
            ("hbo max", "Max"),
            ("max.com", "Max"),
            ("office 365", "Microsoft 365"),
            ("disneyplus", "Disney+"),
            ("yt premium", "YouTube Premium"),
        ]

        for (pattern, searchTerm) in bankAliasPatterns {
            if rawLower.contains(pattern) || keyLower.contains(pattern) {
                let results = LogoManager.shared.searchServices(matching: searchTerm, limit: 1)
                if let entry = results.first {
                    return entry
                }
                return LogoEntry(name: searchTerm, domain: "", category: "general", logoFile: "")
            }
        }

        // Strategy 2: Search the full logo database (300+ services)
        // Extract meaningful words from the transaction description and try each one
        // against the logo DB. This catches Netflix, Hulu, Spotify, Adobe, Planet Fitness, etc.
        // without needing to maintain a separate hardcoded list for each.
        let searchTerms = extractSearchTerms(from: keyLower, raw: rawLower)

        for term in searchTerms {
            let results = LogoManager.shared.searchServices(matching: term, limit: 1)
            if let entry = results.first {
                // Verify the match is meaningful — the service name should actually relate
                // to the search term (avoid false matches like "shell" matching "Seashell App")
                let entryNameLower = entry.name.lowercased()
                if entryNameLower.hasPrefix(term) || term.contains(entryNameLower) ||
                   entryNameLower.contains(term) {
                    return entry
                }
            }
        }

        return nil
    }

    // Extract meaningful search terms from a transaction description
    // "NETFLIX.COM" -> ["netflix.com", "netflix"]
    // "PLANET FITNESS" -> ["planet fitness", "planet"]
    // "ADOBE CREATIVE CLOUD" -> ["adobe creative cloud", "adobe creative", "adobe"]
    private func extractSearchTerms(from key: String, raw: String) -> [String] {
        var terms: [String] = []

        // Try the full key first (best chance of exact match)
        let cleaned = key.replacingOccurrences(of: ".com", with: "")
            .replacingOccurrences(of: ".us", with: "")
            .replacingOccurrences(of: ".io", with: "")
            .trimmingCharacters(in: .whitespaces)
        if cleaned.count >= 3 { terms.append(cleaned) }

        // Try the full key with .com (some DB entries include it)
        if key.count >= 3 { terms.append(key) }

        // Try progressively shorter word combinations
        let words = cleaned.components(separatedBy: .whitespaces).filter { $0.count >= 3 }
        if words.count >= 2 {
            // Try first two words together
            terms.append(words.prefix(2).joined(separator: " "))
        }
        // Try each individual word (3+ chars)
        for word in words {
            if !terms.contains(word) {
                terms.append(word)
            }
        }

        // Also try terms from the raw description
        let rawCleaned = raw.replacingOccurrences(of: ".com", with: "")
            .components(separatedBy: .whitespaces)
            .filter { $0.count >= 3 }
        for word in rawCleaned {
            let w = word.lowercased()
            if !terms.contains(w) {
                terms.append(w)
            }
        }

        return terms
    }

    // Classify whether a recurring charge is a bill or a digital subscription
    private func classifyRecurringItem(key: String, amount: Double) -> (ItemType, ItemCategory?) {
        let keyLower = key.lowercased()

        // Bill keywords - high-value recurring payments
        if keyLower.contains("mortgage") { return (.bill, .mortgage) }
        if keyLower.contains("rent") || keyLower.contains("zelle") { return (.bill, .rent) }
        if keyLower.contains("electric") || keyLower.contains("power") { return (.bill, .electric) }
        if keyLower.contains("water") { return (.bill, .water) }
        if keyLower.contains("gas") && keyLower.contains("utility") { return (.bill, .gas) }
        if keyLower.contains("internet") || keyLower.contains("comcast") || keyLower.contains("spectrum") || keyLower.contains("att") { return (.bill, .internet) }
        if keyLower.contains("insurance") { return (.bill, .insurance) }
        if keyLower.contains("car payment") || keyLower.contains("auto loan") { return (.bill, .carPayment) }
        if keyLower.contains("loan") { return (.bill, .loanPayment) }

        // High-value threshold: items over $500/mo are likely bills, not subscriptions
        if amount >= 500 { return (.bill, .general) }

        // Everything else is a subscription
        return (.subscription, nil)
    }

    // Resolve a clean display name from the normalized key and raw description
    private func resolveDisplayName(key: String, rawDescription: String) -> String {
        // Try matching against logo database first
        let searchTerms = key.components(separatedBy: " ")
        for term in searchTerms where term.count >= 3 {
            let results = LogoManager.shared.searchServices(matching: term, limit: 1)
            if let match = results.first {
                return match.name
            }
        }

        // Also try common brand extraction from raw description
        let brandMappings: [String: String] = [
            "netflix": "Netflix",
            "hulu": "Hulu",
            "adobe": "Adobe Creative Cloud",
            "planet fitness": "Planet Fitness",
            "icloud": "iCloud+",
            "apple.com/bill - icloud": "iCloud+",
            "apple.com/bill - tv": "Apple TV+",
            "apple tv": "Apple TV+",
            "amazon prime": "Amazon Prime",
            "amzamazon prime": "Amazon Prime",
            "spotify": "Spotify",
            "disney": "Disney+",
            "chase mortgage": "Chase Mortgage",
            "zelle": "Zelle Transfer",
        ]

        let keyLower = key.lowercased()
        for (pattern, name) in brandMappings {
            if keyLower.contains(pattern) {
                return name
            }
        }

        // Fallback: title-case the normalized key
        return key.split(separator: " ").map { word in
            let w = String(word)
            return w.prefix(1).uppercased() + w.dropFirst().lowercased()
        }.joined(separator: " ")
    }

    private func parseCSVLine(_ line: String) -> [String] {
        var fields: [String] = []
        var current = ""
        var inQuotes = false
        for char in line {
            if char == "\"" { inQuotes.toggle() }
            else if char == "," && !inQuotes { fields.append(current); current = "" }
            else { current.append(char) }
        }
        fields.append(current)
        return fields
    }
}

// =============================================================================
// MARK: - DOCUMENT SCANNER VIEW
// =============================================================================

struct DocumentScannerView: UIViewControllerRepresentable {
    @Binding var scannedImages: [UIImage]
    @Environment(\.dismiss) var dismiss

    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let scanner = VNDocumentCameraViewController()
        scanner.delegate = context.coordinator
        return scanner
    }

    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        let parent: DocumentScannerView

        init(_ parent: DocumentScannerView) {
            self.parent = parent
        }

        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
            var images: [UIImage] = []
            for i in 0..<scan.pageCount {
                images.append(scan.imageOfPage(at: i))
            }
            parent.scannedImages = images
            parent.dismiss()
        }

        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            parent.dismiss()
        }

        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: Error) {
            parent.dismiss()
        }
    }
}

// =============================================================================
// MARK: - IMPORT VIEW (Cloudless Import)
// =============================================================================

struct ImportView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var store: SubscriptionStore
    @EnvironmentObject var settings: AppSettings
    @StateObject private var importManager = ImportManager()

    @State private var showingPhotoPicker = false
    @State private var showingDocumentScanner = false
    @State private var showingFilePicker = false
    @State private var selectedPhotos: [PhotosPickerItem] = []
    @State private var scannedImages: [UIImage] = []
    @State private var showingResults = false

    // Duplicate detection state
    @State private var showingDuplicateAlert = false
    @State private var duplicateNames: [String] = []
    @State private var pendingSubscriptions: [DetectedSubscription] = []

    // Sequential add flow state
    @State private var currentItemToAdd: DetectedSubscription? = nil
    @State private var subscriptionsToAdd: [DetectedSubscription] = []
    @State private var currentAddIndex = 0

    // OCR debug view state
    @State private var showingRawOCR = false

    // IAP limit enforcement during import
    @StateObject private var iapManager = IAPManager.shared
    @State private var showingImportLimitAlert = false
    @State private var showingUnlockSheet = false
    private let importBonusKey = "importBonusItemUsed"

    var body: some View {
        NavigationView {
            ZStack {
                Theme.backgroundGradient.ignoresSafeArea()

                if importManager.isProcessing {
                    processingView
                } else if showingResults {
                    resultsView
                } else {
                    sourceSelectionView
                }
            }
            .navigationTitle("Cloudless Import")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(Theme.accentOrange)
                }
            }
            .photosPicker(isPresented: $showingPhotoPicker, selection: $selectedPhotos, maxSelectionCount: 10, matching: .images)
            .onChange(of: selectedPhotos) { items in
                Task { await processSelectedPhotos(items) }
            }
            .onChange(of: scannedImages) { images in
                if !images.isEmpty {
                    Task { await importManager.processImages(images) }
                    showingResults = true
                }
            }
            .fullScreenCover(isPresented: $showingDocumentScanner) {
                DocumentScannerView(scannedImages: $scannedImages)
            }
            .fileImporter(isPresented: $showingFilePicker, allowedContentTypes: [.commaSeparatedText]) { result in
                if case .success(let url) = result {
                    Task {
                        await importManager.processCSV(url)
                        await MainActor.run { showingResults = true }
                    }
                }
            }
            .alert("Duplicate Subscriptions", isPresented: $showingDuplicateAlert) {
                Button("Add Anyway", role: .destructive) {
                    startAddFlow(with: pendingSubscriptions)
                }
                Button("Skip Duplicates") {
                    let existingNames = Set(store.subscriptions.map { $0.name.lowercased() })
                    let nonDuplicates = pendingSubscriptions.filter { !existingNames.contains($0.name.lowercased()) }
                    if !nonDuplicates.isEmpty {
                        startAddFlow(with: nonDuplicates)
                    }
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("You already have \(duplicateNames.joined(separator: ", ")) in your subscriptions. Would you like to add them anyway?")
            }
            .sheet(item: $currentItemToAdd) { item in
                ImportAddSubscriptionView(
                    detectedItem: item,
                    currentIndex: currentAddIndex + 1,
                    totalCount: subscriptionsToAdd.count,
                    onSave: { subscription in
                        store.add(subscription)
                        moveToNextOrFinish()
                    },
                    onSkip: {
                        moveToNextOrFinish()
                    },
                    onCancel: {
                        currentItemToAdd = nil
                    }
                )
                .environmentObject(settings)
                .interactiveDismissDisabled()
            }
            .alert("You've Hit the Free Limit!", isPresented: $showingImportLimitAlert) {
                Button("Add One More — On Us") {
                    continueWithBonusItem()
                }
                Button("Unlock Unlimited") {
                    showingUnlockSheet = true
                }
                Button("Done for Now", role: .cancel) {
                    currentItemToAdd = nil
                    dismiss()
                }
            } message: {
                let remaining = subscriptionsToAdd.count - currentAddIndex - 1
                Text("You're tracking \(store.activeItems.count) items — nice work! We'll let you add one more as a gift. You still have \(remaining) item\(remaining == 1 ? "" : "s") waiting to import. Unlock unlimited to add them all.")
            }
            .sheet(isPresented: $showingUnlockSheet) {
                UnlockView()
            }
            .onChange(of: iapManager.isPremium) { isPremium in
                // If user just purchased, resume the add flow
                if isPremium && currentAddIndex < subscriptionsToAdd.count - 1 {
                    currentAddIndex += 1
                    currentItemToAdd = subscriptionsToAdd[currentAddIndex]
                }
            }
        }
    }

    private func startAddFlow(with items: [DetectedSubscription]) {
        subscriptionsToAdd = items
        currentAddIndex = 0
        guard !items.isEmpty else { return }

        // If free user is already at/over the limit before starting, go straight to bonus/paywall
        if !iapManager.isPremium && store.activeItems.count >= IAPManager.freeItemLimit {
            let bonusUsed = UserDefaults.standard.bool(forKey: importBonusKey)
            if !bonusUsed {
                showingImportLimitAlert = true
            } else {
                showingUnlockSheet = true
            }
        } else {
            currentItemToAdd = items[0]
        }
    }

    private func moveToNextOrFinish() {
        // Check if there are more items to add
        guard currentAddIndex < subscriptionsToAdd.count - 1 else {
            currentItemToAdd = nil
            dismiss()
            return
        }

        // If premium, no limits — keep going
        guard !iapManager.isPremium else {
            currentAddIndex += 1
            currentItemToAdd = subscriptionsToAdd[currentAddIndex]
            return
        }

        // Free user: check against item limit
        let currentCount = store.activeItems.count
        let atLimit = currentCount >= IAPManager.freeItemLimit

        if atLimit {
            // Check if they've used their import bonus yet
            let bonusUsed = UserDefaults.standard.bool(forKey: importBonusKey)

            if !bonusUsed {
                // Offer the bonus item
                currentItemToAdd = nil  // Dismiss current sheet first
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    showingImportLimitAlert = true
                }
            } else {
                // Bonus already used — hard paywall
                currentItemToAdd = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    showingUnlockSheet = true
                }
            }
        } else {
            // Still under limit, keep going
            currentAddIndex += 1
            currentItemToAdd = subscriptionsToAdd[currentAddIndex]
        }
    }

    // Continue the add flow after the bonus item is granted
    private func continueWithBonusItem() {
        UserDefaults.standard.set(true, forKey: importBonusKey)
        currentAddIndex += 1
        currentItemToAdd = subscriptionsToAdd[currentAddIndex]
    }

    private var sourceSelectionView: some View {
        VStack(spacing: 24) {
            Text("Choose Import Source")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .padding(.top, 20)

            Text("Load your subscriptions automagically using any of these options. No bank connectivity needed.")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)

            VStack(spacing: 16) {
                ImportSourceButton(
                    icon: "photo.on.rectangle.angled",
                    title: "Screenshots",
                    subtitle: "Select from Photo Library"
                ) {
                    showingPhotoPicker = true
                }

                ImportSourceButton(
                    icon: "doc.viewfinder",
                    title: "Scan Document",
                    subtitle: "Use camera to scan bills"
                ) {
                    showingDocumentScanner = true
                }

                ImportSourceButton(
                    icon: "doc.text",
                    title: "CSV File",
                    subtitle: "Import from spreadsheet"
                ) {
                    showingFilePicker = true
                }
            }
            .padding(.horizontal, 20)

            Spacer()

            Text("Cloudless Import analyzes your documents locally.\nNo data is sent to any server.")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.bottom, 40)
        }
    }

    private var processingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
                .tint(Theme.accentOrange)
            Text(importManager.processingStatus)
                .font(.system(size: 16))
                .foregroundColor(.white.opacity(0.8))
        }
    }

    private var resultsView: some View {
        VStack(spacing: 0) {
            if importManager.detectedSubscriptions.isEmpty {
                VStack(spacing: 16) {
                    Spacer()
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 48))
                        .foregroundColor(.white.opacity(0.5))
                    Text("No subscriptions detected")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white)
                    Text("Try a different image or document")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.6))

                    Button("Try Again") {
                        showingResults = false
                        importManager.detectedSubscriptions = []
                        selectedPhotos = []
                        scannedImages = []
                    }
                    .foregroundColor(Theme.accentOrange)
                    .padding(.top, 20)

                    // Show raw OCR text even when nothing detected — helps troubleshoot
                    if !importManager.rawOCRText.isEmpty {
                        VStack(spacing: 0) {
                            Button(action: { withAnimation { showingRawOCR.toggle() } }) {
                                HStack {
                                    Image(systemName: showingRawOCR ? "eye.slash" : "eye")
                                        .font(.system(size: 14))
                                    Text("Raw OCR Text")
                                        .font(.system(size: 13, weight: .medium))
                                    Spacer()
                                    Text("\(importManager.rawOCRText.components(separatedBy: .newlines).filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }.count) lines")
                                        .font(.system(size: 12))
                                        .foregroundColor(.white.opacity(0.5))
                                    Image(systemName: showingRawOCR ? "chevron.up" : "chevron.down")
                                        .font(.system(size: 12))
                                }
                                .foregroundColor(.white.opacity(0.7))
                                .padding(12)
                                .background(Color.black.opacity(0.3))
                                .clipShape(
                                    UnevenRoundedRectangle(topLeadingRadius: 10, bottomLeadingRadius: showingRawOCR ? 0 : 10,
                                                           bottomTrailingRadius: showingRawOCR ? 0 : 10, topTrailingRadius: 10)
                                )
                            }

                            if showingRawOCR {
                                ScrollView {
                                    Text(importManager.rawOCRText)
                                        .font(.system(size: 11, design: .monospaced))
                                        .foregroundColor(.green.opacity(0.8))
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(12)
                                        .textSelection(.enabled)
                                }
                                .frame(maxHeight: 300)
                                .background(Color.black.opacity(0.6))
                                .clipShape(
                                    UnevenRoundedRectangle(topLeadingRadius: 0, bottomLeadingRadius: 10,
                                                           bottomTrailingRadius: 10, topTrailingRadius: 0)
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                    }

                    Spacer()
                }
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    let subCount = importManager.detectedSubscriptions.filter { $0.detectedItemType == .subscription }.count
                    let billCount = importManager.detectedSubscriptions.filter { $0.detectedItemType == .bill }.count
                    let summaryParts = [
                        subCount > 0 ? "\(subCount) subscription\(subCount == 1 ? "" : "s")" : nil,
                        billCount > 0 ? "\(billCount) recurring bill\(billCount == 1 ? "" : "s")" : nil
                    ].compactMap { $0 }
                    Text("Found \(summaryParts.joined(separator: " and "))")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.top, 16)

                    Text("Select items to add:")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.horizontal, 20)
                }

                ScrollView {
                    VStack(spacing: 12) {
                        ForEach($importManager.detectedSubscriptions) { $item in
                            DetectedItemRow(item: $item)
                        }

                        // Raw OCR Text debug viewer
                        if !importManager.rawOCRText.isEmpty {
                            VStack(spacing: 0) {
                                Button(action: { withAnimation { showingRawOCR.toggle() } }) {
                                    HStack {
                                        Image(systemName: showingRawOCR ? "eye.slash" : "eye")
                                            .font(.system(size: 14))
                                        Text("Raw OCR Text")
                                            .font(.system(size: 13, weight: .medium))
                                        Spacer()
                                        Text("\(importManager.rawOCRText.components(separatedBy: .newlines).filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }.count) lines")
                                            .font(.system(size: 12))
                                            .foregroundColor(.white.opacity(0.5))
                                        Image(systemName: showingRawOCR ? "chevron.up" : "chevron.down")
                                            .font(.system(size: 12))
                                    }
                                    .foregroundColor(.white.opacity(0.7))
                                    .padding(12)
                                    .background(Color.black.opacity(0.3))
                                    .cornerRadius(showingRawOCR ? 0 : 10)
                                    .clipShape(
                                        UnevenRoundedRectangle(topLeadingRadius: 10, bottomLeadingRadius: showingRawOCR ? 0 : 10,
                                                               bottomTrailingRadius: showingRawOCR ? 0 : 10, topTrailingRadius: 10)
                                    )
                                }

                                if showingRawOCR {
                                    ScrollView {
                                        Text(importManager.rawOCRText)
                                            .font(.system(size: 11, design: .monospaced))
                                            .foregroundColor(.green.opacity(0.8))
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .padding(12)
                                            .textSelection(.enabled)
                                    }
                                    .frame(maxHeight: 300)
                                    .background(Color.black.opacity(0.6))
                                    .clipShape(
                                        UnevenRoundedRectangle(topLeadingRadius: 0, bottomLeadingRadius: 10,
                                                               bottomTrailingRadius: 10, topTrailingRadius: 0)
                                    )
                                }
                            }
                            .padding(.top, 8)
                        }
                    }
                    .padding(20)
                }

                // Add Selected Button
                let selectedCount = importManager.detectedSubscriptions.filter { $0.isSelected }.count
                Button(action: addSelectedSubscriptions) {
                    Text("Add \(selectedCount) Item\(selectedCount == 1 ? "" : "s")")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(selectedCount > 0 ? Theme.accentOrange : Color.gray)
                        .cornerRadius(12)
                }
                .disabled(selectedCount == 0)
                .padding(20)
            }
        }
    }

    private func processSelectedPhotos(_ items: [PhotosPickerItem]) async {
        var images: [UIImage] = []
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                images.append(image)
            }
        }
        if !images.isEmpty {
            await importManager.processImages(images)
            await MainActor.run { showingResults = true }
        }
    }

    private func addSelectedSubscriptions() {
        let selected = importManager.detectedSubscriptions.filter { $0.isSelected }

        // Check for duplicates
        let existingNames = Set(store.subscriptions.map { $0.name.lowercased() })
        let duplicates = selected.filter { existingNames.contains($0.name.lowercased()) }

        if !duplicates.isEmpty {
            // Store pending subscriptions and show alert
            pendingSubscriptions = selected
            duplicateNames = duplicates.map { $0.name }
            showingDuplicateAlert = true
        } else {
            // No duplicates, start the sequential add flow
            startAddFlow(with: selected)
        }
    }
}

struct ImportSourceButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundColor(Theme.accentOrange)
                    .frame(width: 44)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.6))
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white.opacity(0.4))
            }
            .padding(16)
            .background(Color.black.opacity(0.3))
            .cornerRadius(12)
        }
    }
}

struct DetectedItemRow: View {
    @Binding var item: DetectedSubscription

    var body: some View {
        HStack(spacing: 14) {
            // Checkbox
            Button(action: { item.isSelected.toggle() }) {
                Image(systemName: item.isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundColor(item.isSelected ? Theme.accentOrange : .white.opacity(0.4))
            }

            // Logo
            LogoImageView(serviceName: item.name, size: 40)

            // Name and amount
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(item.name)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                    if item.detectedItemType == .bill {
                        Text("BILL")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.6))
                            .cornerRadius(4)
                    }
                }

                if let amount = item.amount {
                    Text(String(format: "$%.2f/mo", amount))
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                }
            }

            Spacer()
        }
        .padding(12)
        .background(Color.black.opacity(item.isSelected ? 0.4 : 0.2))
        .cornerRadius(10)
    }
}

// =============================================================================
// MARK: - IMPORT ADD SUBSCRIPTION VIEW (Sequential Add Flow)
// =============================================================================

struct ImportAddSubscriptionView: View {
    @EnvironmentObject var settings: AppSettings

    let detectedItem: DetectedSubscription
    let currentIndex: Int
    let totalCount: Int
    let onSave: (Subscription) -> Void
    let onSkip: () -> Void
    let onCancel: () -> Void

    @State private var name: String = ""
    @State private var itemType: ItemType = .subscription
    @State private var category: ItemCategory = .general
    @State private var costCents: Int = 0
    @State private var billingCycle: BillingCycle = .monthly
    @State private var startDate = Date()
    @State private var renewalDate = Date().addingTimeInterval(30 * 24 * 60 * 60)
    @State private var paymentMethod: PaymentMethod = .creditCard
    @State private var autoRenewal = true

    private var costValue: Double { Double(costCents) / 100.0 }
    private var isFormValid: Bool { !name.isEmpty && costCents > 0 }

    var body: some View {
        NavigationView {
            ZStack {
                Theme.backgroundGradient.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        // Progress indicator
                        HStack {
                            Text("Adding \(currentIndex) of \(totalCount)")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white.opacity(0.7))
                            Spacer()
                        }
                        .padding(.horizontal, 4)

                        // Logo preview
                        HStack {
                            LogoImageView(serviceName: name, size: 60)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(name.isEmpty ? "Service Name" : name)
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.white)
                                if costCents > 0 {
                                    Text("\(settings.currency.symbol)\(String(format: "%.2f", costValue))/\(billingCycle.shortName)")
                                        .font(.system(size: 14))
                                        .foregroundColor(Theme.accentOrange)
                                }
                            }
                            Spacer()
                        }
                        .padding(16)
                        .background(Color.black.opacity(0.3))
                        .cornerRadius(12)

                        // Service Name (usually pre-filled)
                        FormField(title: "Service Name") {
                            TextField("e.g., Netflix", text: $name)
                                .textFieldStyle(CustomTextFieldStyle())
                        }

                        // Category
                        FormField(title: "Category") {
                            Picker("", selection: $category) {
                                ForEach(itemType == .bill ? ItemCategory.billCategories : ItemCategory.subscriptionCategories, id: \.self) { cat in
                                    HStack {
                                        Image(systemName: cat.icon)
                                        Text(cat.displayName)
                                    }
                                    .tag(cat)
                                }
                            }
                            .pickerStyle(.menu)
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(Color.black.opacity(0.3))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .tint(.white)
                        }

                        // Cost and Billing Cycle
                        HStack(spacing: 12) {
                            FormField(title: "Cost") {
                                CurrencyInputField(cents: $costCents, currencySymbol: settings.currency.symbol)
                            }
                            FormField(title: "Billing Cycle") {
                                Picker("", selection: $billingCycle) {
                                    ForEach(BillingCycle.allCases) { cycle in
                                        Text(cycle.displayName).tag(cycle)
                                    }
                                }
                                .pickerStyle(.menu)
                                .frame(maxWidth: .infinity)
                                .padding(12)
                                .background(Color.black.opacity(0.3))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .tint(.white)
                            }
                        }

                        // Dates
                        HStack(spacing: 12) {
                            FormField(title: "Start Date") {
                                DatePicker("", selection: $startDate, displayedComponents: .date)
                                    .datePickerStyle(.compact)
                                    .labelsHidden()
                                    .padding(8)
                                    .background(Color.black.opacity(0.3))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .tint(Theme.accentOrange)
                            }
                            FormField(title: "Next Renewal") {
                                DatePicker("", selection: $renewalDate, displayedComponents: .date)
                                    .datePickerStyle(.compact)
                                    .labelsHidden()
                                    .padding(8)
                                    .background(Color.black.opacity(0.3))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .tint(Theme.accentOrange)
                            }
                        }

                        // Payment Method
                        FormField(title: "Payment Method") {
                            Picker("", selection: $paymentMethod) {
                                ForEach(PaymentMethod.allCases) { method in
                                    HStack {
                                        Image(systemName: method.icon)
                                        Text(method.displayName)
                                    }
                                    .tag(method)
                                }
                            }
                            .pickerStyle(.menu)
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(Color.black.opacity(0.3))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .tint(.white)
                        }

                        // Auto Renewal Toggle
                        HStack {
                            Text("Auto Renewal")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white.opacity(0.9))
                            Spacer()
                            Toggle("", isOn: $autoRenewal)
                                .tint(Theme.accentOrange)
                        }
                        .padding(12)
                        .background(Color.black.opacity(0.3))
                        .clipShape(RoundedRectangle(cornerRadius: 8))

                        // Action Buttons
                        VStack(spacing: 12) {
                            Button(action: saveAndNext) {
                                Text(currentIndex == totalCount ? "Save" : "Save & Next")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(isFormValid ? Theme.accentOrange : Color.gray)
                                    .cornerRadius(12)
                            }
                            .disabled(!isFormValid)

                            if totalCount > 1 {
                                Button(action: onSkip) {
                                    Text("Skip This One")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.white.opacity(0.7))
                                }
                            }
                        }
                        .padding(.top, 8)
                    }
                    .padding(24)
                }
            }
            .navigationTitle("Add \(itemType.displayName)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { onCancel() }
                        .foregroundColor(Theme.accentOrange)
                }
            }
            .toolbarBackground(Theme.backgroundGreenLight, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
        .onAppear {
            // Pre-fill with detected data
            name = detectedItem.name
            itemType = detectedItem.detectedItemType
            if let amount = detectedItem.amount {
                costCents = Int(amount * 100)
            }
            // Use auto-detected category for bills, or map from logo database
            if let detectedCat = detectedItem.detectedCategory {
                category = detectedCat
            } else if let entry = detectedItem.matchedEntry {
                category = mapCategory(entry.category)
            }
        }
    }

    private func saveAndNext() {
        let subscription = Subscription(
            name: name,
            itemType: itemType,
            category: category,
            cost: costValue,
            billingCycle: billingCycle,
            startDate: startDate,
            renewalDate: renewalDate,
            paymentMethod: paymentMethod,
            autoRenewal: autoRenewal
        )
        onSave(subscription)
    }

    private func mapCategory(_ csvCategory: String?) -> ItemCategory {
        guard let cat = csvCategory?.lowercased() else { return .general }
        switch cat {
        case "video_streaming": return .streaming
        case "music_audio": return .music
        case "gaming": return .entertainment
        case "fitness", "wellness": return .exercise
        case "productivity", "developer_tools": return .techTool
        case "news_media", "reading": return .publication
        default: return .general
        }
    }
}

// =============================================================================
// MARK: - UNLOCK PAYWALL VIEW
// =============================================================================

struct UnlockView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var iapManager = IAPManager.shared
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var isRestoring = false

    var body: some View {
        ZStack {
            Theme.backgroundGradient.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 16) {
                        Image(systemName: "lock.open.fill")
                            .font(.system(size: 60))
                            .foregroundColor(Theme.accentOrange)

                        Text("The Subscription Reformation")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)

                        Text("Stop Renting. Start Owning.")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Theme.accentOrange)

                        Text("You've reached the Rule of 5. You're now tracking your core essentials, but your financial audit is just beginning.")
                            .font(.system(size: 15))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                    .padding(.top, 40)

                    // Unlock Section
                    VStack(spacing: 12) {
                        Text("Unlock Unlimited Mastery")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)

                        Text("A one-time charge to secure your financial future. No monthly \"rent\" for an app that helps you stop paying rent.")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                    .padding(.top, 8)

                    // Features
                    VStack(alignment: .leading, spacing: 16) {
                        Text("What you get:")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.bottom, 4)

                        featureRow(icon: "infinity", title: "Unlimited Tracking", subtitle: "Add every sub, from the gym to the obscure API key.")
                        featureRow(icon: "lock.shield.fill", title: "The Vault", subtitle: "Your data stays private, local, and on-device.")
                        featureRow(icon: "arrow.up.forward.circle.fill", title: "Future-Proof", subtitle: "All future modules and \"Concierge\" features included.")
                    }
                    .padding(.horizontal, 32)
                    .padding(.vertical, 16)

                    Spacer(minLength: 20)

                    // Purchase Button
                    VStack(spacing: 8) {
                        Button(action: {
                            Task {
                                let success = await iapManager.purchase()
                                if success {
                                    dismiss()
                                } else if !iapManager.purchaseInProgress {
                                    errorMessage = "Purchase could not be completed. Please try again."
                                    showError = true
                                }
                            }
                        }) {
                            HStack {
                                if iapManager.purchaseInProgress {
                                    ProgressView()
                                        .tint(.black)
                                } else {
                                    Text("UNLOCK FOREVER - \(iapManager.unlimitedProduct?.displayPrice ?? "$4.99")")
                                        .font(.system(size: 17, weight: .bold))
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Theme.accentOrange)
                            .foregroundColor(.black)
                            .cornerRadius(12)
                        }
                        .disabled(iapManager.purchaseInProgress || isRestoring)

                        Text("One-time payment. No subscriptions. Ever.")
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                            .padding(.top, 4)

                        // Restore Button
                        Button(action: {
                            isRestoring = true
                            Task {
                                let restored = await iapManager.restorePurchases()
                                isRestoring = false
                                if restored {
                                    dismiss()
                                } else {
                                    errorMessage = "No previous purchase found to restore."
                                    showError = true
                                }
                            }
                        }) {
                            if isRestoring {
                                ProgressView()
                                    .tint(.gray)
                            } else {
                                Text("Restore Purchase")
                                    .font(.system(size: 15))
                                    .foregroundColor(.gray)
                            }
                        }
                        .disabled(iapManager.purchaseInProgress || isRestoring)
                        .padding(.top, 8)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                }
            }
        }
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
        .overlay(alignment: .topTrailing) {
            Button(action: { dismiss() }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(.gray)
            }
            .padding(16)
        }
        .task {
            // Ensure products are loaded when view appears
            if iapManager.unlimitedProduct == nil {
                await iapManager.loadProducts()
            }
        }
    }

    private func featureRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundColor(Theme.accentOrange)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)

                Text(subtitle)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

// =============================================================================
// MARK: - HISTORY VIEW
// =============================================================================

struct HistoryView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var settings: AppSettings
    let subscription: Subscription

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.backgroundGradient.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Header with total spent
                        VStack(spacing: 8) {
                            Text("Total Spent")
                                .font(.system(size: 14))
                                .foregroundColor(Color.white.opacity(0.6))
                            Text(String(format: "%@%.2f", settings.currency.symbol, subscription.totalSpent))
                                .font(.system(size: 36, weight: .bold))
                                .foregroundColor(Theme.accentOrange)
                        }
                        .padding(.top, 20)

                        // Price Changes Section
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: "arrow.up.arrow.down.circle.fill")
                                    .foregroundColor(Theme.accentOrange)
                                Text("Price Changes")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                Spacer()
                            }

                            if subscription.priceChanges.isEmpty {
                                Text("No price changes recorded")
                                    .font(.system(size: 14))
                                    .foregroundColor(Color.white.opacity(0.6))
                                    .padding(.vertical, 8)
                            } else {
                                ForEach(subscription.priceChanges) { entry in
                                    PriceChangeRow(entry: entry, currency: settings.currency)
                                }
                            }
                        }
                        .padding(16)
                        .background(Theme.cardBackground)
                        .cornerRadius(12)

                        // Charges Section
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: "creditcard.fill")
                                    .foregroundColor(Theme.accentOrange)
                                Text("Charges")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                Spacer()
                                Text("\(subscription.charges.count) charges")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color.white.opacity(0.6))
                            }

                            if subscription.charges.isEmpty {
                                Text("No charges recorded yet")
                                    .font(.system(size: 14))
                                    .foregroundColor(Color.white.opacity(0.6))
                                    .padding(.vertical, 8)
                            } else {
                                ForEach(subscription.charges) { entry in
                                    ChargeRow(entry: entry, currency: settings.currency)
                                }
                            }
                        }
                        .padding(16)
                        .background(Theme.cardBackground)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("History: \(subscription.name)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(Theme.accentOrange)
                }
            }
            .toolbarBackground(Theme.backgroundGreenLight, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }
}

struct PriceChangeRow: View {
    let entry: HistoryEntry
    let currency: Currency

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.date.shortFormatted)
                    .font(.system(size: 12))
                    .foregroundColor(Color.white.opacity(0.6))
                if let previous = entry.previousAmount {
                    HStack(spacing: 4) {
                        Text(String(format: "%@%.2f", currency.symbol, previous))
                            .strikethrough()
                            .foregroundColor(Color.white.opacity(0.6))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 10))
                            .foregroundColor(Color.white.opacity(0.6))
                        Text(String(format: "%@%.2f", currency.symbol, entry.amount))
                            .foregroundColor(entry.amount > previous ? Theme.deleteRed : .green)
                    }
                    .font(.system(size: 14, weight: .medium))
                }
            }
            Spacer()
            if let previous = entry.previousAmount {
                let diff = entry.amount - previous
                Text(String(format: "%@%@%.2f", diff >= 0 ? "+" : "", currency.symbol, diff))
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(diff >= 0 ? Theme.deleteRed : .green)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color.white.opacity(0.05))
        .cornerRadius(8)
    }
}

struct ChargeRow: View {
    let entry: HistoryEntry
    let currency: Currency

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.date.shortFormatted)
                    .font(.system(size: 12))
                    .foregroundColor(Color.white.opacity(0.6))
                if let note = entry.note, !note.isEmpty {
                    Text(note)
                        .font(.system(size: 11))
                        .foregroundColor(Color.white.opacity(0.5))
                }
            }
            Spacer()
            Text(String(format: "%@%.2f", currency.symbol, entry.amount))
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color.white.opacity(0.05))
        .cornerRadius(8)
    }
}

// =============================================================================
// MARK: - NOTIFICATION MANAGER
// =============================================================================

class NotificationManager {
    static let shared = NotificationManager()
    private let center = UNUserNotificationCenter.current()

    private init() {}

    // Request permission - call this when user adds first subscription
    func requestPermission(completion: @escaping (Bool) -> Void) {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                completion(granted)
            }
        }
    }

    // Schedule notifications for a subscription (X days out + due today)
    @MainActor
    func scheduleNotifications(for subscription: Subscription) {
        // Cancel existing notifications for this subscription first
        cancelNotifications(for: subscription.id)

        let settings = AppSettings.shared
        let calendar = Calendar.current
        let renewalDate = subscription.renewalDate
        let notificationHour = settings.notificationHour
        let daysBefore = settings.notificationDaysBefore
        let currency = settings.currency

        // Format cost with currency
        let formattedCost = subscription.formattedCost(currency: currency)

        // 1. Schedule "X days out" notification
        if let daysOut = calendar.date(byAdding: .day, value: -daysBefore, to: renewalDate) {
            let daysOutComponents = calendar.dateComponents([.year, .month, .day], from: daysOut)
            var triggerComponents = DateComponents()
            triggerComponents.year = daysOutComponents.year
            triggerComponents.month = daysOutComponents.month
            triggerComponents.day = daysOutComponents.day
            triggerComponents.hour = notificationHour
            triggerComponents.minute = 0

            // Only schedule if the date is in the future
            if let triggerDate = calendar.date(from: triggerComponents), triggerDate > Date() {
                let content = UNMutableNotificationContent()
                content.title = "Payment Coming Up"
                content.body = "\(subscription.name) payment in \(daysBefore) day\(daysBefore == 1 ? "" : "s") - \(formattedCost)"
                content.sound = .default

                let trigger = UNCalendarNotificationTrigger(dateMatching: triggerComponents, repeats: false)
                let request = UNNotificationRequest(
                    identifier: "\(subscription.id.uuidString)-advance",
                    content: content,
                    trigger: trigger
                )
                center.add(request)
            }
        }

        // 2. Schedule "due today" notification (always at 8 AM as default)
        let dueDateComponents = calendar.dateComponents([.year, .month, .day], from: renewalDate)
        var dueTriggerComponents = DateComponents()
        dueTriggerComponents.year = dueDateComponents.year
        dueTriggerComponents.month = dueDateComponents.month
        dueTriggerComponents.day = dueDateComponents.day
        dueTriggerComponents.hour = 8  // Due today notification always at 8 AM
        dueTriggerComponents.minute = 0

        // Only schedule if the date is in the future
        if let triggerDate = calendar.date(from: dueTriggerComponents), triggerDate > Date() {
            let content = UNMutableNotificationContent()
            content.title = "Payment Due Today"
            content.body = "\(subscription.name) payment due today - \(formattedCost)"
            content.sound = .default

            let trigger = UNCalendarNotificationTrigger(dateMatching: dueTriggerComponents, repeats: false)
            let request = UNNotificationRequest(
                identifier: "\(subscription.id.uuidString)-today",
                content: content,
                trigger: trigger
            )
            center.add(request)
        }
    }

    // Cancel notifications for a specific subscription
    func cancelNotifications(for subscriptionId: UUID) {
        let identifiers = [
            "\(subscriptionId.uuidString)-advance",
            "\(subscriptionId.uuidString)-today",
            "\(subscriptionId.uuidString)-3day"  // Legacy identifier for cleanup
        ]
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }

    // Cancel all notifications
    func cancelAllNotifications() {
        center.removeAllPendingNotificationRequests()
    }

    // Reschedule all notifications (call after any subscription changes)
    @MainActor
    func rescheduleAllNotifications(for subscriptions: [Subscription]) {
        cancelAllNotifications()
        for subscription in subscriptions {
            scheduleNotifications(for: subscription)
        }
    }
}

// =============================================================================
// MARK: - APP SETTINGS
// =============================================================================

@MainActor
class AppSettings: ObservableObject {
    static let shared = AppSettings()

    @Published var currency: Currency {
        didSet { saveSetting(currency.rawValue, forKey: "currency") }
    }
    @Published var notificationHour: Int {
        didSet { saveSetting(notificationHour, forKey: "notificationHour") }
    }
    @Published var notificationDaysBefore: Int {
        didSet { saveSetting(notificationDaysBefore, forKey: "notificationDaysBefore") }
    }

    private init() {
        // Load saved settings or use defaults
        if let currencyRaw = UserDefaults.standard.string(forKey: "currency"),
           let savedCurrency = Currency(rawValue: currencyRaw) {
            self.currency = savedCurrency
        } else {
            self.currency = .usd
        }

        let savedHour = UserDefaults.standard.integer(forKey: "notificationHour")
        self.notificationHour = savedHour == 0 ? 8 : savedHour  // Default 8 AM

        let savedDays = UserDefaults.standard.integer(forKey: "notificationDaysBefore")
        self.notificationDaysBefore = savedDays == 0 ? 3 : savedDays  // Default 3 days
    }

    private func saveSetting<T>(_ value: T, forKey key: String) {
        UserDefaults.standard.set(value, forKey: key)
    }

    // Format cost with current currency symbol
    func formatCost(_ amount: Double) -> String {
        String(format: "%@%.2f", currency.symbol, amount)
    }

    func formatCostWithCycle(_ amount: Double, cycle: BillingCycle) -> String {
        String(format: "%@%.2f/%@", currency.symbol, amount, cycle.shortName)
    }
}

// =============================================================================
// MARK: - THEME & STYLING
// =============================================================================

struct Theme {
    static let primaryGreen = Color(red: 0/255, green: 66/255, blue: 37/255)
    static let backgroundGreenLight = Color(red: 26/255, green: 77/255, blue: 58/255)
    static let backgroundGreenDark = Color(red: 13/255, green: 40/255, blue: 24/255)
    static let accentOrange = Color(red: 255/255, green: 149/255, blue: 0/255)
    static let deleteRed = Color(red: 255/255, green: 107/255, blue: 107/255)
    static let cardBackground = Color(red: 135/255, green: 206/255, blue: 235/255).opacity(0.25)
    static let cardBorder = Color(red: 135/255, green: 206/255, blue: 235/255).opacity(0.3)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.7)
    static let textMuted = Color.white.opacity(0.5)
    static let backgroundGradient = LinearGradient(
        colors: [backgroundGreenLight, backgroundGreenDark],
        startPoint: .topLeading, endPoint: .bottomTrailing)
    static let cardGradient = LinearGradient(
        colors: [Color(red: 135/255, green: 206/255, blue: 235/255).opacity(0.25),
                 Color(red: 100/255, green: 180/255, blue: 220/255).opacity(0.2)],
        startPoint: .topLeading, endPoint: .bottomTrailing)
    static let buttonGradient = LinearGradient(
        colors: [accentOrange, Color(red: 230/255, green: 138/255, blue: 0/255)],
        startPoint: .topLeading, endPoint: .bottomTrailing)
    static let tabBackground = Color.black.opacity(0.2)
    static let tabActive = primaryGreen
}

struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Theme.cardGradient)
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Theme.cardBorder, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 8)
    }
}

struct PrimaryButtonStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Theme.buttonGradient)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: Theme.accentOrange.opacity(0.3), radius: 4, x: 0, y: 4)
    }
}

struct DeleteButtonStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.system(size: 11, weight: .medium))
            .foregroundColor(Theme.deleteRed)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .background(Theme.deleteRed.opacity(0.2))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.deleteRed, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

extension View {
    func cardStyle() -> some View { modifier(CardStyle()) }
    func primaryButtonStyle() -> some View { modifier(PrimaryButtonStyle()) }
    func deleteButtonStyle() -> some View { modifier(DeleteButtonStyle()) }
}

extension Date {
    var shortFormatted: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: self)
    }
    var mediumFormatted: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: self)
    }
}

// =============================================================================
// MARK: - LOGO MANAGER
// =============================================================================

struct LogoEntry {
    let name: String
    let domain: String
    let category: String
    let logoFile: String
}

class LogoManager {
    static let shared = LogoManager()
    private var logoDatabase: [String: LogoEntry] = [:]
    private var isLoaded = false

    private init() { loadDatabase() }

    private func loadDatabase() {
        guard !isLoaded else { return }
        guard let url = Bundle.main.url(forResource: "logo_database", withExtension: "csv"),
              let content = try? String(contentsOf: url, encoding: .utf8) else {
            loadFallbackDatabase()
            return
        }
        parseCSV(content)
        isLoaded = true
    }

    private func parseCSV(_ content: String) {
        let lines = content.components(separatedBy: "\n")
        for (index, line) in lines.enumerated() {
            guard index > 0, !line.isEmpty else { continue }
            let fields = parseCSVLine(line)
            guard fields.count >= 4 else { continue }
            let name = fields[0].trimmingCharacters(in: CharacterSet(charactersIn: "\""))
            let domain = fields[1].trimmingCharacters(in: CharacterSet(charactersIn: "\""))
            let category = fields[2].trimmingCharacters(in: CharacterSet(charactersIn: "\""))
            let logoFile = fields[3].trimmingCharacters(in: CharacterSet(charactersIn: "\""))
            let entry = LogoEntry(name: name, domain: domain, category: category, logoFile: logoFile)
            logoDatabase[name.lowercased()] = entry
            let firstWord = name.components(separatedBy: " ").first?.lowercased() ?? ""
            if logoDatabase[firstWord] == nil { logoDatabase[firstWord] = entry }
        }
    }

    private func parseCSVLine(_ line: String) -> [String] {
        var fields: [String] = []
        var currentField = ""
        var inQuotes = false
        for char in line {
            if char == "\"" { inQuotes.toggle() }
            else if char == "," && !inQuotes { fields.append(currentField); currentField = "" }
            else { currentField.append(char) }
        }
        fields.append(currentField)
        return fields
    }

    private func loadFallbackDatabase() {
        let fallbackEntries: [(String, String, String, String)] = [
            ("Netflix", "netflix.com", "video_streaming", "Netflix.png"),
            ("Spotify", "spotify.com", "music_audio", "Spotify.png"),
            ("Disney+", "disneyplus.com", "video_streaming", "Disney_.png"),
            ("Hulu", "hulu.com", "video_streaming", "Hulu.png"),
            ("Apple Music", "apple.com", "music_audio", "Apple_Music.png"),
            ("YouTube Premium", "youtube.com", "video_streaming", "YouTube_Premium.png"),
            ("Amazon Prime", "amazon.com", "shopping_membership", "Amazon_Prime.png"),
            ("HBO Max", "max.com", "video_streaming", "Max__HBO_Max_.png"),
            ("Adobe Creative Cloud", "adobe.com", "productivity", "Adobe_Creative_Cloud.png"),
            ("Microsoft 365", "microsoft.com", "productivity", "Microsoft_365.png"),
            ("iCloud+", "icloud.com", "cloud_storage", "iCloud_.png"),
            ("Google One", "one.google.com", "cloud_storage", "Google_One.png"),
            ("ChatGPT Plus", "openai.com", "developer_tools", "ChatGPT_Plus.png"),
            ("NordVPN", "nordvpn.com", "security_vpn", "NordVPN.png"),
            ("Calm", "calm.com", "wellness", "Calm.png"),
            ("Peloton", "onepeloton.com", "fitness", "Peloton.png")
        ]
        for (name, domain, category, logoFile) in fallbackEntries {
            let entry = LogoEntry(name: name, domain: domain, category: category, logoFile: logoFile)
            logoDatabase[name.lowercased()] = entry
        }
        isLoaded = true
    }

    func getAssetName(for serviceName: String) -> String? {
        let searchKey = serviceName.lowercased()
        if let entry = logoDatabase[searchKey], !entry.logoFile.isEmpty {
            return entry.logoFile.replacingOccurrences(of: ".png", with: "")
        }
        let firstWord = searchKey.components(separatedBy: " ").first ?? searchKey
        if let entry = logoDatabase[firstWord], !entry.logoFile.isEmpty {
            return entry.logoFile.replacingOccurrences(of: ".png", with: "")
        }
        for (key, entry) in logoDatabase where !entry.logoFile.isEmpty {
            if key.contains(searchKey) || searchKey.contains(key) {
                return entry.logoFile.replacingOccurrences(of: ".png", with: "")
            }
        }
        return nil
    }

    func getLogoFileName(for serviceName: String) -> String? {
        guard let assetName = getAssetName(for: serviceName) else { return nil }
        return assetName + ".png"
    }

    func getCategory(for serviceName: String) -> String? {
        logoDatabase[serviceName.lowercased()]?.category
    }

    // Search for matching services (for autocomplete)
    func searchServices(matching query: String, limit: Int = 5) -> [LogoEntry] {
        guard !query.isEmpty else { return [] }
        let searchKey = query.lowercased()

        // Get unique entries (avoid duplicates from first-word aliases)
        var seen = Set<String>()
        var results: [LogoEntry] = []

        for (_, entry) in logoDatabase {
            let nameLower = entry.name.lowercased()
            // Match if name starts with query or contains query
            if nameLower.hasPrefix(searchKey) || nameLower.contains(searchKey) {
                if !seen.contains(entry.name) {
                    seen.insert(entry.name)
                    results.append(entry)
                }
            }
        }

        // Sort: prefix matches first, then alphabetically
        results.sort { a, b in
            let aStarts = a.name.lowercased().hasPrefix(searchKey)
            let bStarts = b.name.lowercased().hasPrefix(searchKey)
            if aStarts && !bStarts { return true }
            if !aStarts && bStarts { return false }
            return a.name < b.name
        }

        return Array(results.prefix(limit))
    }

    // Get all unique service names (for reference)
    func getAllServiceNames() -> [String] {
        var seen = Set<String>()
        var names: [String] = []
        for (_, entry) in logoDatabase {
            if !seen.contains(entry.name) {
                seen.insert(entry.name)
                names.append(entry.name)
            }
        }
        return names.sorted()
    }

    static func generateColor(for name: String) -> Color {
        let colors: [Color] = [
            Color(red: 255/255, green: 107/255, blue: 107/255),
            Color(red: 78/255, green: 205/255, blue: 196/255),
            Color(red: 69/255, green: 183/255, blue: 209/255),
            Color(red: 150/255, green: 206/255, blue: 180/255),
            Color(red: 254/255, green: 202/255, blue: 87/255),
            Color(red: 255/255, green: 159/255, blue: 243/255),
            Color(red: 84/255, green: 160/255, blue: 255/255),
        ]
        var hash = 0
        for char in name { hash = Int(char.asciiValue ?? 0) &+ ((hash << 5) &- hash) }
        return colors[abs(hash) % colors.count]
    }

    static func getInitials(for name: String) -> String {
        let words = name.components(separatedBy: " ")
        return words.prefix(2).compactMap { $0.first }.map { String($0) }.joined().uppercased()
    }
}

// =============================================================================
// MARK: - VIEWS
// =============================================================================

// MARK: - Content View (Main)
struct ContentView: View {
    @EnvironmentObject var store: SubscriptionStore
    @StateObject private var settings = AppSettings.shared
    @State private var selectedTab = 0
    @State private var showingSettings = false
    @State private var showingImport = false

    var body: some View {
        ZStack {
            Theme.backgroundGradient.ignoresSafeArea()
            VStack(spacing: 0) {
                HeaderView(showingSettings: $showingSettings, showingImport: $showingImport)
                DashboardView()
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 16)
                TabNavigationView(selectedTab: $selectedTab)
                    .padding(.horizontal, 20)
                TabView(selection: $selectedTab) {
                    SubscriptionsTabView().tag(0)
                    BillsTabView().tag(1)
                    RenewalsTabView().tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                // Fixed ad banner at bottom
                WBIAdBannerView()
            }
        }
        .preferredColorScheme(.dark)
        .environmentObject(settings)
        .sheet(isPresented: $showingSettings) {
            SettingsView()
                .environmentObject(settings)
                .environmentObject(store)
        }
        .sheet(isPresented: $showingImport) {
            ImportView()
                .environmentObject(store)
                .environmentObject(settings)
        }
    }
}

// MARK: - Header View
struct HeaderView: View {
    @Binding var showingSettings: Bool
    @Binding var showingImport: Bool

    var body: some View {
        HStack {
            // Import button (left side)
            Button(action: { showingImport = true }) {
                VStack(spacing: 2) {
                    Image(systemName: "square.and.arrow.down")
                        .font(.system(size: 22, weight: .medium))
                    Text("ADD SUBS")
                        .font(.system(size: 12, weight: .bold))
                        .tracking(0.5)
                        .fixedSize()
                }
                .foregroundColor(Theme.accentOrange)
                .contentShape(Rectangle())
            }
            .buttonStyle(PlainButtonStyle())

            Spacer()
            HStack(spacing: 12) {
                SharkLogoView().frame(width: 32, height: 32)
                Text("Subscription Killer")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
            }
            Spacer()

            // Settings gear button (right side)
            Button(action: { showingSettings = true }) {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 20))
                    .foregroundColor(Theme.accentOrange)
            }
            .frame(width: 32)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color(red: 38/255, green: 115/255, blue: 88/255).opacity(0.95))
    }
}

// MARK: - Shark Logo View
struct SharkLogoView: View {
    var body: some View {
        Image("SharkLogo")
            .resizable()
            .scaledToFit()
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

// MARK: - Tab Navigation View
struct TabNavigationView: View {
    @Binding var selectedTab: Int

    var body: some View {
        HStack(spacing: 0) {
            TabButton(title: "Subscriptions", isSelected: selectedTab == 0) {
                withAnimation(.easeInOut(duration: 0.2)) { selectedTab = 0 }
            }
            TabButton(title: "Bills", isSelected: selectedTab == 1) {
                withAnimation(.easeInOut(duration: 0.2)) { selectedTab = 1 }
            }
            TabButton(title: "Payments", isSelected: selectedTab == 2) {
                withAnimation(.easeInOut(duration: 0.2)) { selectedTab = 2 }
            }
        }
        .background(Theme.tabBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(4)
        .background(Theme.tabBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Tab Button
struct TabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? .white : .white.opacity(0.6))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(isSelected ? Theme.tabActive : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
}

// MARK: - Dashboard View
struct DashboardView: View {
    @EnvironmentObject var store: SubscriptionStore
    @EnvironmentObject var settings: AppSettings
    @State private var selectedDashboardTab = 0  // 0 = Subscriptions, 1 = Bills, 2 = Total

    private var monthlyCost: String {
        switch selectedDashboardTab {
        case 0: return store.formattedSubscriptionMonthlyCost(currency: settings.currency)
        case 1: return store.formattedBillMonthlyCost(currency: settings.currency)
        default: return store.formattedTotalMonthlyCost(currency: settings.currency)
        }
    }

    private var annualCost: String {
        switch selectedDashboardTab {
        case 0: return store.formattedSubscriptionAnnualCost(currency: settings.currency)
        case 1: return store.formattedBillAnnualCost(currency: settings.currency)
        default: return store.formattedTotalAnnualCost(currency: settings.currency)
        }
    }

    private var itemCount: Int {
        switch selectedDashboardTab {
        case 0: return store.subscriptionCount
        case 1: return store.billCount
        default: return store.subscriptionCount + store.billCount
        }
    }

    private var itemLabel: String {
        switch selectedDashboardTab {
        case 0: return "subscription"
        case 1: return "bill"
        default: return "item"
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Dashboard Tab Selector
            HStack(spacing: 0) {
                DashboardTabButton(title: "Subscriptions", isSelected: selectedDashboardTab == 0) {
                    withAnimation(.easeInOut(duration: 0.2)) { selectedDashboardTab = 0 }
                }
                DashboardTabButton(title: "Bills", isSelected: selectedDashboardTab == 1) {
                    withAnimation(.easeInOut(duration: 0.2)) { selectedDashboardTab = 1 }
                }
                DashboardTabButton(title: "Total", isSelected: selectedDashboardTab == 2) {
                    withAnimation(.easeInOut(duration: 0.2)) { selectedDashboardTab = 2 }
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)

            // Cost tiles row
            HStack(spacing: 0) {
                VStack(spacing: 2) {
                    Text("MONTHLY")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1.2)
                        .foregroundColor(Theme.accentOrange)
                    Text(monthlyCost)
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(Theme.accentOrange)
                        .shadow(color: Theme.accentOrange.opacity(0.3), radius: 8, x: 0, y: 2)
                    Text("per month")
                        .font(.system(size: 10, weight: .regular))
                        .foregroundColor(Theme.accentOrange.opacity(0.8))
                }
                .frame(maxWidth: .infinity)

                Rectangle()
                    .fill(LinearGradient(colors: [.clear, Color(red: 135/255, green: 206/255, blue: 235/255).opacity(0.4), .clear],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: 1, height: 40)

                VStack(spacing: 2) {
                    Text("ANNUAL")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1.2)
                        .foregroundColor(Theme.accentOrange)
                    Text(annualCost)
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(Theme.accentOrange)
                        .shadow(color: Theme.accentOrange.opacity(0.3), radius: 8, x: 0, y: 2)
                    Text("per year")
                        .font(.system(size: 10, weight: .regular))
                        .foregroundColor(Theme.accentOrange.opacity(0.8))
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 20)

            // Divider line
            Rectangle()
                .fill(LinearGradient(colors: [.clear, Color(red: 135/255, green: 206/255, blue: 235/255).opacity(0.4), .clear],
                                     startPoint: .leading, endPoint: .trailing))
                .frame(height: 1)
                .padding(.horizontal, 16)

            // Item count row (skinny)
            HStack {
                Text("\(itemCount) active \(itemLabel)\(itemCount == 1 ? "" : "s")")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(Theme.accentOrange.opacity(0.9))
            }
            .padding(.vertical, 6)
        }
        .cardStyle()
    }
}

// MARK: - Dashboard Tab Button
struct DashboardTabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(isSelected ? .white : .white.opacity(0.5))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(isSelected ? Theme.accentOrange.opacity(0.3) : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 6))
        }
    }
}

// MARK: - Subscriptions Tab View
struct SubscriptionsTabView: View {
    @EnvironmentObject var store: SubscriptionStore
    @EnvironmentObject var settings: AppSettings
    @StateObject private var iapManager = IAPManager.shared
    @State private var showingAddSheet = false
    @State private var showingUnlockSheet = false
    @State private var draggingItemID: UUID?

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Button(action: {
                    if iapManager.canAddItem(currentCount: store.activeItems.count) {
                        showingAddSheet = true
                    } else {
                        showingUnlockSheet = true
                    }
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "plus")
                            .font(.system(size: 13, weight: .semibold))
                        Text("Add Subscription")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 10)
                    .background(Theme.buttonGradient)
                    .clipShape(Capsule())
                    .shadow(color: Theme.accentOrange.opacity(0.3), radius: 4, x: 0, y: 3)
                }
                .padding(.top, 14)

                if store.subscriptions.isEmpty {
                    EmptySubscriptionsView()
                } else {
                    LazyVStack(spacing: 10) {
                        // Active subscriptions (draggable)
                        ForEach(store.activeSubscriptions.sorted { $0.sortOrder < $1.sortOrder }) { subscription in
                            SubscriptionCardView(subscription: subscription)
                                .id("\(subscription.id)-active")
                                .onDrag {
                                    draggingItemID = subscription.id
                                    return NSItemProvider(object: subscription.id.uuidString as NSString)
                                }
                                .onDrop(of: [.text], delegate: SubscriptionDropDelegate(
                                    item: subscription,
                                    store: store,
                                    draggingItemID: $draggingItemID
                                ))
                        }
                        // Archived subscriptions (not draggable)
                        ForEach(store.archivedSubscriptions.sorted { $0.sortOrder < $1.sortOrder }) { subscription in
                            SubscriptionCardView(subscription: subscription)
                                .id("\(subscription.id)-archived")
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .sheet(isPresented: $showingAddSheet) {
            AddSubscriptionView()
        }
        .sheet(isPresented: $showingUnlockSheet) {
            UnlockView()
        }
    }
}

// MARK: - Subscription Drop Delegate
struct SubscriptionDropDelegate: DropDelegate {
    let item: Subscription
    let store: SubscriptionStore
    @Binding var draggingItemID: UUID?

    func performDrop(info: DropInfo) -> Bool {
        draggingItemID = nil
        return true
    }

    func dropEntered(info: DropInfo) {
        guard let draggingID = draggingItemID, draggingID != item.id else { return }

        // Only work with active subscriptions for reordering
        let activeOnly = store.activeSubscriptions.sorted { $0.sortOrder < $1.sortOrder }
        guard let fromIndex = activeOnly.firstIndex(where: { $0.id == draggingID }),
              let toIndex = activeOnly.firstIndex(where: { $0.id == item.id }) else { return }

        withAnimation(.easeInOut(duration: 0.2)) {
            store.moveActive(fromIndex: fromIndex, toIndex: toIndex)
        }
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        return DropProposal(operation: .move)
    }
}

// MARK: - Empty Subscriptions View
struct EmptySubscriptionsView: View {
    var body: some View {
        VStack(spacing: 16) {
            Text("📱").font(.system(size: 48))
            Text("No subscriptions yet")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white.opacity(0.8))
            Text("Tap the button above to add your first subscription")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.5))
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 60)
        .padding(.horizontal, 20)
    }
}

// MARK: - Bills Tab View
struct BillsTabView: View {
    @EnvironmentObject var store: SubscriptionStore
    @EnvironmentObject var settings: AppSettings
    @StateObject private var iapManager = IAPManager.shared
    @State private var showingAddSheet = false
    @State private var showingUnlockSheet = false
    @State private var draggingItemID: UUID?

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Button(action: {
                    if iapManager.canAddItem(currentCount: store.activeItems.count) {
                        showingAddSheet = true
                    } else {
                        showingUnlockSheet = true
                    }
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "plus")
                            .font(.system(size: 13, weight: .semibold))
                        Text("Add Bill")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 10)
                    .background(Theme.buttonGradient)
                    .clipShape(Capsule())
                    .shadow(color: Theme.accentOrange.opacity(0.3), radius: 4, x: 0, y: 3)
                }
                .padding(.top, 14)

                if store.sortedBills.isEmpty {
                    EmptyBillsView()
                } else {
                    LazyVStack(spacing: 10) {
                        // Active bills (draggable)
                        ForEach(store.activeBills.sorted { $0.sortOrder < $1.sortOrder }) { bill in
                            BillCardView(bill: bill)
                                .id("\(bill.id)-active")
                                .onDrag {
                                    draggingItemID = bill.id
                                    return NSItemProvider(object: bill.id.uuidString as NSString)
                                }
                                .onDrop(of: [.text], delegate: BillDropDelegate(
                                    item: bill,
                                    store: store,
                                    draggingItemID: $draggingItemID
                                ))
                        }
                        // Archived bills (not draggable)
                        ForEach(store.archivedBills.sorted { $0.sortOrder < $1.sortOrder }) { bill in
                            BillCardView(bill: bill)
                                .id("\(bill.id)-archived")
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .sheet(isPresented: $showingAddSheet) {
            AddBillView()
        }
        .sheet(isPresented: $showingUnlockSheet) {
            UnlockView()
        }
    }
}

// MARK: - Bill Drop Delegate
struct BillDropDelegate: DropDelegate {
    let item: Subscription
    let store: SubscriptionStore
    @Binding var draggingItemID: UUID?

    func performDrop(info: DropInfo) -> Bool {
        draggingItemID = nil
        return true
    }

    func dropEntered(info: DropInfo) {
        guard let draggingID = draggingItemID, draggingID != item.id else { return }

        // Only work with active bills for reordering
        let activeOnly = store.activeBills.sorted { $0.sortOrder < $1.sortOrder }
        guard let fromIndex = activeOnly.firstIndex(where: { $0.id == draggingID }),
              let toIndex = activeOnly.firstIndex(where: { $0.id == item.id }) else { return }

        withAnimation(.easeInOut(duration: 0.2)) {
            store.moveBills(fromIndex: fromIndex, toIndex: toIndex)
        }
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        return DropProposal(operation: .move)
    }
}

// MARK: - Empty Bills View
struct EmptyBillsView: View {
    var body: some View {
        VStack(spacing: 16) {
            Text("🧾").font(.system(size: 48))
            Text("No bills yet")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white.opacity(0.8))
            Text("Tap the button above to add your first bill")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.5))
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 60)
        .padding(.horizontal, 20)
    }
}

// MARK: - Bill Card View
struct BillCardView: View {
    @EnvironmentObject var store: SubscriptionStore
    @EnvironmentObject var settings: AppSettings
    let bill: Subscription
    @State private var showingArchiveAlert = false
    @State private var showingPermanentDeleteAlert = false
    @State private var showingHistory = false

    private var isArchived: Bool { bill.isArchived }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .center, spacing: 10) {
                LogoImageView(serviceName: bill.name, size: 28)
                    .opacity(isArchived ? 0.5 : 1.0)
                    .grayscale(isArchived ? 0.8 : 0)
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 6) {
                        Text(bill.name)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(isArchived ? .white.opacity(0.5) : .white)
                        if isArchived {
                            Text("ARCHIVED")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(.white.opacity(0.6))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.white.opacity(0.15))
                                .clipShape(Capsule())
                        }
                    }
                    Text(bill.formattedCost(currency: settings.currency))
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(isArchived ? Theme.accentOrange.opacity(0.5) : Theme.accentOrange)
                }
                Spacer()

                // Category icon upper right
                VStack(spacing: 1) {
                    Image(systemName: bill.category.icon)
                        .font(.system(size: 14))
                        .foregroundColor(isArchived ? Theme.accentOrange.opacity(0.4) : Theme.accentOrange.opacity(0.8))
                    Text(bill.category.displayName)
                        .font(.system(size: 8, weight: .medium))
                        .foregroundColor(isArchived ? Theme.textSecondary.opacity(0.5) : Theme.textSecondary)
                }
            }

            Rectangle().fill(Theme.cardBorder.opacity(isArchived ? 0.5 : 1.0)).frame(height: 1).padding(.vertical, 2)

            HStack(alignment: .top) {
                // Left side: Detail rows
                VStack(alignment: .leading, spacing: 2) {
                    DetailRow(label: "Billing Cycle:", value: bill.billingCycle.displayName, dimmed: isArchived)
                    DetailRow(label: "Due Date:", value: bill.renewalDate.shortFormatted, dimmed: isArchived)
                    DetailRow(label: "Payment Method:", value: bill.paymentMethod.displayName, dimmed: isArchived)
                    DetailRow(label: "Auto Pay:", value: bill.autoRenewal ? "Enabled" : "Disabled", dimmed: isArchived)
                }

                Spacer()

                // Right side: History button (center-right, below line)
                Button(action: { showingHistory = true }) {
                    VStack(spacing: 2) {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 24))
                            .foregroundColor(isArchived ? .gray.opacity(0.5) : Theme.accentOrange)
                        Text("History")
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(isArchived ? Theme.textSecondary.opacity(0.5) : Theme.textSecondary)
                    }
                    .frame(width: 50)
                }
            }

            // Different buttons for archived vs active bills
            if isArchived {
                HStack(spacing: 12) {
                    Button(action: {
                        withAnimation { store.reactivate(id: bill.id) }
                    }) {
                        Text("Reactivate")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(Theme.accentOrange)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 5)
                            .background(Theme.accentOrange.opacity(0.2))
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.accentOrange, lineWidth: 1))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }

                    Button(action: { showingPermanentDeleteAlert = true }) {
                        Text("Permanent Delete")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(Theme.deleteRed)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 5)
                            .background(Theme.deleteRed.opacity(0.2))
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.deleteRed, lineWidth: 1))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
                .padding(.top, 2)
            } else {
                Button(action: { showingArchiveAlert = true }) {
                    Text("Delete Bill").deleteButtonStyle()
                }
                .padding(.top, 2)
            }
        }
        .padding(12)
        .cardStyle()
        .sheet(isPresented: $showingHistory) {
            HistoryView(subscription: bill)
                .environmentObject(settings)
        }
        .alert("Archive Bill", isPresented: $showingArchiveAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Archive", role: .destructive) {
                withAnimation { store.archive(id: bill.id) }
            }
        } message: {
            Text("Archive \(bill.name)? You can reactivate it later.")
        }
        .alert("Permanently Delete", isPresented: $showingPermanentDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete Forever", role: .destructive) {
                withAnimation { store.permanentDelete(id: bill.id) }
            }
        } message: {
            Text("Permanently delete \(bill.name)? This cannot be undone.")
        }
    }
}

// MARK: - Renewals Tab View (Payments - Shows both Subs and Bills)
struct RenewalsTabView: View {
    @EnvironmentObject var store: SubscriptionStore

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if store.upcomingRenewals.isEmpty {
                    EmptyRenewalsView().padding(.top, 20)
                } else {
                    LazyVStack(spacing: 16) {
                        ForEach(store.upcomingRenewals) { item in
                            PaymentCardView(item: item)
                        }
                    }
                    .padding(.top, 20)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
    }
}

// MARK: - Empty Renewals View
struct EmptyRenewalsView: View {
    var body: some View {
        VStack(spacing: 16) {
            Text("📅").font(.system(size: 48))
            Text("No upcoming payments")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white.opacity(0.8))
            Text("Add subscriptions or bills to track their payment dates")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.5))
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 60)
        .padding(.horizontal, 20)
    }
}

// MARK: - Payment Card View (Unified for Subs and Bills in Payments tab)
struct PaymentCardView: View {
    @EnvironmentObject var settings: AppSettings
    let item: Subscription

    private var daysText: String {
        let days = item.daysUntilRenewal
        if days == 0 { return "Today" }
        else if days == 1 { return "Tomorrow" }
        else { return "\(days) days" }
    }
    private var isUrgent: Bool { item.daysUntilRenewal <= 3 }
    private var typeLabel: String { item.itemType == .subscription ? "SUB" : "BILL" }
    private var typeColor: Color { item.itemType == .subscription ? Color.blue.opacity(0.8) : Color.green.opacity(0.8) }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .center, spacing: 10) {
                LogoImageView(serviceName: item.name, size: 28)
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 6) {
                        Text(item.name)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                        // Type badge
                        Text(typeLabel)
                            .font(.system(size: 8, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(typeColor)
                            .clipShape(Capsule())
                    }
                    Text(item.formattedCost(currency: settings.currency))
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(Theme.accentOrange)
                }
                Spacer()
                // Category icon upper right
                VStack(spacing: 1) {
                    Image(systemName: item.category.icon)
                        .font(.system(size: 14))
                        .foregroundColor(Theme.accentOrange.opacity(0.8))
                    Text(item.category.displayName)
                        .font(.system(size: 8, weight: .medium))
                        .foregroundColor(Theme.textSecondary)
                }
            }

            Rectangle().fill(Theme.cardBorder).frame(height: 1).padding(.vertical, 2)

            VStack(spacing: 2) {
                DetailRow(label: "Payment Date:", value: item.renewalDate.shortFormatted)
                HStack {
                    Text("Days Until Payment:")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(Theme.accentOrange)
                        .frame(width: 120, alignment: .trailing)
                    Text(daysText)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(isUrgent ? Theme.accentOrange : .white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(isUrgent ? Theme.accentOrange.opacity(0.2) : Color.white.opacity(0.1))
                        .clipShape(Capsule())
                    Spacer()
                }
                DetailRow(label: "Payment Method:", value: item.paymentMethod.displayName)
                DetailRow(label: item.itemType == .subscription ? "Auto Renewal:" : "Auto Pay:", value: item.autoRenewal ? "Enabled" : "Disabled")
            }
        }
        .padding(12)
        .cardStyle()
        .overlay(isUrgent ? RoundedRectangle(cornerRadius: 20).stroke(Theme.accentOrange.opacity(0.5), lineWidth: 2) : nil)
    }
}

// MARK: - Logo Image View
struct LogoImageView: View {
    let serviceName: String
    let size: CGFloat

    var body: some View {
        Group {
            if let assetName = LogoManager.shared.getAssetName(for: serviceName),
               let uiImage = UIImage(named: assetName) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: size, height: size)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: size * 0.2))
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: size * 0.2)
                        .fill(LogoManager.generateColor(for: serviceName))
                    Text(LogoManager.getInitials(for: serviceName))
                        .font(.system(size: size * 0.35, weight: .bold))
                        .foregroundColor(.white)
                }
                .frame(width: size, height: size)
            }
        }
    }
}

// MARK: - Subscription Card View
struct SubscriptionCardView: View {
    @EnvironmentObject var store: SubscriptionStore
    @EnvironmentObject var settings: AppSettings
    let subscription: Subscription
    @State private var showingArchiveAlert = false
    @State private var showingPermanentDeleteAlert = false
    @State private var showingHistory = false

    private var isArchived: Bool { subscription.isArchived }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .center, spacing: 10) {
                LogoImageView(serviceName: subscription.name, size: 28)
                    .opacity(isArchived ? 0.5 : 1.0)
                    .grayscale(isArchived ? 0.8 : 0)
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 6) {
                        Text(subscription.name)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(isArchived ? .white.opacity(0.5) : .white)
                        if isArchived {
                            Text("ARCHIVED")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(.white.opacity(0.6))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.white.opacity(0.15))
                                .clipShape(Capsule())
                        }
                    }
                    Text(subscription.formattedCost(currency: settings.currency))
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(isArchived ? Theme.accentOrange.opacity(0.5) : Theme.accentOrange)
                }
                Spacer()

                // Category icon upper right
                VStack(spacing: 1) {
                    Image(systemName: subscription.category.icon)
                        .font(.system(size: 14))
                        .foregroundColor(isArchived ? Theme.accentOrange.opacity(0.4) : Theme.accentOrange.opacity(0.8))
                    Text(subscription.category.displayName)
                        .font(.system(size: 8, weight: .medium))
                        .foregroundColor(isArchived ? Theme.textSecondary.opacity(0.5) : Theme.textSecondary)
                }
            }

            Rectangle().fill(Theme.cardBorder.opacity(isArchived ? 0.5 : 1.0)).frame(height: 1).padding(.vertical, 2)

            HStack(alignment: .top) {
                // Left side: Detail rows
                VStack(alignment: .leading, spacing: 2) {
                    DetailRow(label: "Billing Cycle:", value: subscription.billingCycle.displayName, dimmed: isArchived)
                    DetailRow(label: "Start Date:", value: subscription.startDate.shortFormatted, dimmed: isArchived)
                    DetailRow(label: "Next Payment:", value: subscription.renewalDate.shortFormatted, dimmed: isArchived)
                    DetailRow(label: "Payment Method:", value: subscription.paymentMethod.displayName, dimmed: isArchived)
                    DetailRow(label: "Auto Renewal:", value: subscription.autoRenewal ? "Enabled" : "Disabled", dimmed: isArchived)
                }

                Spacer()

                // Right side: History button (center-right, below line)
                Button(action: { showingHistory = true }) {
                    VStack(spacing: 2) {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 24))
                            .foregroundColor(isArchived ? .gray.opacity(0.5) : Theme.accentOrange)
                        Text("History")
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(isArchived ? Theme.textSecondary.opacity(0.5) : Theme.textSecondary)
                    }
                    .frame(width: 50)
                }
            }

            // Different buttons for archived vs active subscriptions
            if isArchived {
                // Archived: Show Reactivate and Permanent Delete buttons
                HStack(spacing: 12) {
                    Button(action: {
                        withAnimation { store.reactivate(id: subscription.id) }
                    }) {
                        Text("Reactivate")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(Theme.accentOrange)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 5)
                            .background(Theme.accentOrange.opacity(0.2))
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.accentOrange, lineWidth: 1))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }

                    Button(action: { showingPermanentDeleteAlert = true }) {
                        Text("Permanent Delete")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(Theme.deleteRed)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 5)
                            .background(Theme.deleteRed.opacity(0.2))
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.deleteRed, lineWidth: 1))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
                .padding(.top, 2)
            } else {
                // Active: Show Archive (Delete) button
                Button(action: { showingArchiveAlert = true }) {
                    Text("Delete Subscription").deleteButtonStyle()
                }
                .padding(.top, 2)
            }
        }
        .padding(12)
        .cardStyle()
        .sheet(isPresented: $showingHistory) {
            HistoryView(subscription: subscription)
                .environmentObject(settings)
        }
        .alert("Archive Subscription", isPresented: $showingArchiveAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Archive", role: .destructive) {
                withAnimation { store.archive(id: subscription.id) }
            }
        } message: {
            Text("Archive \(subscription.name)? You can reactivate it later.")
        }
        .alert("Permanently Delete", isPresented: $showingPermanentDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete Forever", role: .destructive) {
                withAnimation { store.permanentDelete(id: subscription.id) }
            }
        } message: {
            Text("Permanently delete \(subscription.name)? This cannot be undone.")
        }
    }
}

// MARK: - Detail Row
struct DetailRow: View {
    let label: String
    let value: String
    var dimmed: Bool = false

    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(dimmed ? Theme.accentOrange.opacity(0.5) : Theme.accentOrange)
                .frame(width: 120, alignment: .trailing)
            Text(value)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(dimmed ? .white.opacity(0.5) : .white)
                .shadow(color: .black.opacity(dimmed ? 0.25 : 0.5), radius: 1, x: 0, y: 1)
            Spacer()
        }
    }
}

// MARK: - Renewal Card View
struct RenewalCardView: View {
    @EnvironmentObject var settings: AppSettings
    let subscription: Subscription

    private var daysText: String {
        let days = subscription.daysUntilRenewal
        if days == 0 { return "Today" }
        else if days == 1 { return "Tomorrow" }
        else { return "\(days) days" }
    }
    private var isUrgent: Bool { subscription.daysUntilRenewal <= 3 }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 10) {
                LogoImageView(serviceName: subscription.name, size: 32)
                VStack(alignment: .leading, spacing: 2) {
                    Text(subscription.name)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    Text(subscription.formattedCost(currency: settings.currency))
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Theme.accentOrange)
                }
                Spacer()
                // Category icon upper right
                VStack(spacing: 2) {
                    Image(systemName: subscription.category.icon)
                        .font(.system(size: 16))
                        .foregroundColor(Theme.accentOrange.opacity(0.8))
                    Text(subscription.category.displayName)
                        .font(.system(size: 8, weight: .medium))
                        .foregroundColor(Theme.textSecondary)
                }
            }
            .padding(.bottom, 4)

            Rectangle().fill(Theme.cardBorder).frame(height: 1).padding(.vertical, 4)

            VStack(spacing: 4) {
                DetailRow(label: "Payment Date:", value: subscription.renewalDate.shortFormatted)
                HStack {
                    Text("Days Until Payment:")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(Theme.accentOrange)
                        .frame(width: 120, alignment: .trailing)
                    Text(daysText)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(isUrgent ? Theme.accentOrange : .white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(isUrgent ? Theme.accentOrange.opacity(0.2) : Color.white.opacity(0.1))
                        .clipShape(Capsule())
                    Spacer()
                }
                DetailRow(label: "Payment Method:", value: subscription.paymentMethod.displayName)
                DetailRow(label: "Auto Renewal:", value: subscription.autoRenewal ? "Enabled" : "Disabled")
            }
        }
        .padding(16)
        .cardStyle()
        .overlay(isUrgent ? RoundedRectangle(cornerRadius: 20).stroke(Theme.accentOrange.opacity(0.5), lineWidth: 2) : nil)
    }
}

// MARK: - Add Subscription View
struct AddSubscriptionView: View {
    @EnvironmentObject var store: SubscriptionStore
    @EnvironmentObject var settings: AppSettings
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var category: SubscriptionCategory = .general
    @State private var costCents: Int = 0  // Store as cents for easy formatting
    @State private var billingCycle: BillingCycle = .monthly
    @State private var startDate = Date()
    @State private var renewalDate = Date().addingTimeInterval(30 * 24 * 60 * 60)
    @State private var paymentMethod: PaymentMethod = .creditCard
    @State private var autoRenewal = true

    // Autocomplete state
    @State private var suggestions: [LogoEntry] = []
    @State private var showSuggestions = false
    @FocusState private var isNameFieldFocused: Bool
    @State private var showingImport = false

    private var costValue: Double { Double(costCents) / 100.0 }
    private var isFormValid: Bool { !name.isEmpty && costCents > 0 }

    var body: some View {
        NavigationView {
            ZStack {
                Theme.backgroundGradient.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        // Service Name with Autocomplete
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Service Name")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white.opacity(0.9))

                            TextField("e.g., Netflix", text: $name)
                                .textFieldStyle(CustomTextFieldStyle())
                                .focused($isNameFieldFocused)
                                .onChange(of: name) { newValue in
                                    if newValue.count >= 1 {
                                        suggestions = LogoManager.shared.searchServices(matching: newValue, limit: 5)
                                        showSuggestions = !suggestions.isEmpty && isNameFieldFocused
                                    } else {
                                        suggestions = []
                                        showSuggestions = false
                                    }
                                }
                                .onChange(of: isNameFieldFocused) { focused in
                                    if focused && name.count >= 1 {
                                        suggestions = LogoManager.shared.searchServices(matching: name, limit: 5)
                                        showSuggestions = !suggestions.isEmpty
                                    } else if !focused {
                                        // Delay hiding to allow tap on suggestion
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                            showSuggestions = false
                                        }
                                    }
                                }

                            // Autocomplete suggestions dropdown
                            if showSuggestions {
                                VStack(spacing: 0) {
                                    ForEach(suggestions, id: \.name) { entry in
                                        Button(action: {
                                            selectSuggestion(entry)
                                        }) {
                                            HStack(spacing: 12) {
                                                LogoImageView(serviceName: entry.name, size: 28)
                                                Text(entry.name)
                                                    .font(.system(size: 14, weight: .medium))
                                                    .foregroundColor(.white)
                                                Spacer()
                                            }
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 10)
                                            .background(Color.white.opacity(0.05))
                                        }
                                        .buttonStyle(PlainButtonStyle())

                                        if entry.name != suggestions.last?.name {
                                            Divider().background(Color.white.opacity(0.1))
                                        }
                                    }
                                }
                                .background(Color.black.opacity(0.4))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.accentOrange.opacity(0.3), lineWidth: 1))
                            }
                        }
                        FormField(title: "Category") {
                            Picker("", selection: $category) {
                                ForEach(ItemCategory.subscriptionCategories, id: \.self) { cat in
                                    HStack {
                                        Image(systemName: cat.icon)
                                        Text(cat.displayName)
                                    }
                                    .tag(cat)
                                }
                            }
                            .pickerStyle(.menu)
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(Color.black.opacity(0.3))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .tint(.white)
                        }
                        HStack(spacing: 12) {
                            FormField(title: "Cost") {
                                CurrencyInputField(cents: $costCents, currencySymbol: settings.currency.symbol)
                            }
                            FormField(title: "Billing Cycle") {
                                Picker("", selection: $billingCycle) {
                                    ForEach(BillingCycle.allCases) { cycle in
                                        Text(cycle.displayName).tag(cycle)
                                    }
                                }
                                .pickerStyle(.menu)
                                .frame(maxWidth: .infinity)
                                .padding(12)
                                .background(Color.black.opacity(0.3))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .tint(.white)
                            }
                        }
                        HStack(spacing: 12) {
                            FormField(title: "Start Date") {
                                DatePicker("", selection: $startDate, displayedComponents: .date)
                                    .datePickerStyle(.compact)
                                    .labelsHidden()
                                    .padding(8)
                                    .background(Color.black.opacity(0.3))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .tint(Theme.accentOrange)
                            }
                            FormField(title: "Next Renewal") {
                                DatePicker("", selection: $renewalDate, displayedComponents: .date)
                                    .datePickerStyle(.compact)
                                    .labelsHidden()
                                    .padding(8)
                                    .background(Color.black.opacity(0.3))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .tint(Theme.accentOrange)
                            }
                        }
                        FormField(title: "Payment Method") {
                            Picker("", selection: $paymentMethod) {
                                ForEach(PaymentMethod.allCases) { method in
                                    HStack {
                                        Image(systemName: method.icon)
                                        Text(method.displayName)
                                    }
                                    .tag(method)
                                }
                            }
                            .pickerStyle(.menu)
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(Color.black.opacity(0.3))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .tint(.white)
                        }
                        FormField(title: "Auto Renewal") {
                            Picker("", selection: $autoRenewal) {
                                Text("Yes").tag(true)
                                Text("No").tag(false)
                            }
                            .pickerStyle(.segmented)
                            .padding(4)
                            .background(Color.black.opacity(0.3))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        Button(action: saveSubscription) {
                            Text("Save Subscription").primaryButtonStyle()
                        }
                        .disabled(!isFormValid)
                        .opacity(isFormValid ? 1.0 : 0.5)
                        .padding(.top, 8)
                    }
                    .padding(24)
                }
            }
            .navigationTitle("Add Subscription")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(Theme.accentOrange)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Import") { showingImport = true }
                        .foregroundColor(Theme.accentOrange)
                }
            }
            .toolbarBackground(Theme.backgroundGreenLight, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .sheet(isPresented: $showingImport) {
                ImportView()
                    .environmentObject(store)
                    .environmentObject(settings)
            }
        }
    }

    private func saveSubscription() {
        let subscription = Subscription(name: name, category: category, cost: costValue, billingCycle: billingCycle,
                                         startDate: startDate, renewalDate: renewalDate,
                                         paymentMethod: paymentMethod, autoRenewal: autoRenewal)

        // Request notification permission on first subscription add
        let isFirstSubscription = store.subscriptions.isEmpty
        if isFirstSubscription {
            NotificationManager.shared.requestPermission { _ in
                // Permission result doesn't change our behavior - we add either way
            }
        }

        store.add(subscription)
        dismiss()
    }

    private func selectSuggestion(_ entry: LogoEntry) {
        name = entry.name
        suggestions = []
        showSuggestions = false
        isNameFieldFocused = false
    }
}

// MARK: - Add Bill View
struct AddBillView: View {
    @EnvironmentObject var store: SubscriptionStore
    @EnvironmentObject var settings: AppSettings
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var category: ItemCategory = .utilities
    @State private var costCents: Int = 0
    @State private var billingCycle: BillingCycle = .monthly
    @State private var dueDate = Date().addingTimeInterval(30 * 24 * 60 * 60)
    @State private var paymentMethod: PaymentMethod = .bankTransfer
    @State private var autoPay = false

    // Autocomplete state
    @State private var suggestions: [LogoEntry] = []
    @State private var showSuggestions = false
    @FocusState private var isNameFieldFocused: Bool
    @State private var showingImport = false

    private var costValue: Double { Double(costCents) / 100.0 }
    private var isFormValid: Bool { !name.isEmpty && costCents > 0 }

    var body: some View {
        NavigationView {
            ZStack {
                Theme.backgroundGradient.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        // Bill Name with Autocomplete
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Bill Name")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white.opacity(0.9))

                            TextField("e.g., Electric Company", text: $name)
                                .textFieldStyle(CustomTextFieldStyle())
                                .focused($isNameFieldFocused)
                                .onChange(of: name) { newValue in
                                    if newValue.count >= 1 {
                                        suggestions = LogoManager.shared.searchServices(matching: newValue, limit: 5)
                                        showSuggestions = !suggestions.isEmpty && isNameFieldFocused
                                    } else {
                                        suggestions = []
                                        showSuggestions = false
                                    }
                                }
                                .onChange(of: isNameFieldFocused) { focused in
                                    if focused && name.count >= 1 {
                                        suggestions = LogoManager.shared.searchServices(matching: name, limit: 5)
                                        showSuggestions = !suggestions.isEmpty
                                    } else if !focused {
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                            showSuggestions = false
                                        }
                                    }
                                }

                            // Autocomplete suggestions dropdown
                            if showSuggestions {
                                VStack(spacing: 0) {
                                    ForEach(suggestions, id: \.name) { entry in
                                        Button(action: {
                                            selectSuggestion(entry)
                                        }) {
                                            HStack(spacing: 12) {
                                                LogoImageView(serviceName: entry.name, size: 28)
                                                Text(entry.name)
                                                    .font(.system(size: 14, weight: .medium))
                                                    .foregroundColor(.white)
                                                Spacer()
                                            }
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 10)
                                            .background(Color.white.opacity(0.05))
                                        }
                                        .buttonStyle(PlainButtonStyle())

                                        if entry.name != suggestions.last?.name {
                                            Divider().background(Color.white.opacity(0.1))
                                        }
                                    }
                                }
                                .background(Color.black.opacity(0.4))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.accentOrange.opacity(0.3), lineWidth: 1))
                            }
                        }
                        FormField(title: "Category") {
                            Picker("", selection: $category) {
                                ForEach(ItemCategory.billCategories, id: \.self) { cat in
                                    HStack {
                                        Image(systemName: cat.icon)
                                        Text(cat.displayName)
                                    }
                                    .tag(cat)
                                }
                            }
                            .pickerStyle(.menu)
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(Color.black.opacity(0.3))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .tint(.white)
                        }
                        HStack(spacing: 12) {
                            FormField(title: "Amount") {
                                CurrencyInputField(cents: $costCents, currencySymbol: settings.currency.symbol)
                            }
                            FormField(title: "Billing Cycle") {
                                Picker("", selection: $billingCycle) {
                                    ForEach(BillingCycle.allCases) { cycle in
                                        Text(cycle.displayName).tag(cycle)
                                    }
                                }
                                .pickerStyle(.menu)
                                .frame(maxWidth: .infinity)
                                .padding(12)
                                .background(Color.black.opacity(0.3))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .tint(.white)
                            }
                        }
                        FormField(title: "Due Date") {
                            DatePicker("", selection: $dueDate, displayedComponents: .date)
                                .datePickerStyle(.compact)
                                .labelsHidden()
                                .padding(8)
                                .background(Color.black.opacity(0.3))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .tint(Theme.accentOrange)
                        }
                        FormField(title: "Payment Method") {
                            Picker("", selection: $paymentMethod) {
                                ForEach(PaymentMethod.allCases) { method in
                                    HStack {
                                        Image(systemName: method.icon)
                                        Text(method.displayName)
                                    }
                                    .tag(method)
                                }
                            }
                            .pickerStyle(.menu)
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(Color.black.opacity(0.3))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .tint(.white)
                        }
                        FormField(title: "Auto Pay") {
                            Picker("", selection: $autoPay) {
                                Text("Yes").tag(true)
                                Text("No").tag(false)
                            }
                            .pickerStyle(.segmented)
                            .padding(4)
                            .background(Color.black.opacity(0.3))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        Button(action: saveBill) {
                            Text("Save Bill").primaryButtonStyle()
                        }
                        .disabled(!isFormValid)
                        .opacity(isFormValid ? 1.0 : 0.5)
                        .padding(.top, 8)
                    }
                    .padding(24)
                }
            }
            .navigationTitle("Add Bill")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(Theme.accentOrange)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Import") { showingImport = true }
                        .foregroundColor(Theme.accentOrange)
                }
            }
            .toolbarBackground(Theme.backgroundGreenLight, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .sheet(isPresented: $showingImport) {
                ImportView()
                    .environmentObject(store)
                    .environmentObject(settings)
            }
        }
    }

    private func saveBill() {
        let bill = Subscription(
            name: name,
            itemType: .bill,
            category: category,
            cost: costValue,
            billingCycle: billingCycle,
            startDate: Date(),
            renewalDate: dueDate,
            paymentMethod: paymentMethod,
            autoRenewal: autoPay
        )

        // Request notification permission on first item add
        let isFirstItem = store.subscriptions.isEmpty
        if isFirstItem {
            NotificationManager.shared.requestPermission { _ in }
        }

        store.add(bill)
        dismiss()
    }

    private func selectSuggestion(_ entry: LogoEntry) {
        name = entry.name
        suggestions = []
        showSuggestions = false
        isNameFieldFocused = false
    }
}

// MARK: - Currency Input Field
struct CurrencyInputField: View {
    @Binding var cents: Int
    let currencySymbol: String

    @State private var displayText: String = "0.00"

    // Format cents as dollars with decimal (e.g., 1599 -> "15.99")
    private func formatCents(_ value: Int) -> String {
        let dollars = Double(value) / 100.0
        return String(format: "%.2f", dollars)
    }

    var body: some View {
        HStack(spacing: 4) {
            Text(currencySymbol)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white.opacity(0.7))

            TextField("0.00", text: $displayText)
                .keyboardType(.numberPad)
                .foregroundColor(.white)
                .onChange(of: displayText) { newValue in
                    // Extract only digits from input
                    let digits = newValue.filter { $0.isNumber }

                    // Convert to cents
                    let newCents = Int(digits) ?? 0

                    // Update the binding
                    cents = newCents

                    // Format and update display
                    let formatted = formatCents(newCents)
                    if displayText != formatted {
                        displayText = formatted
                    }
                }
                .onAppear {
                    // Initialize display from cents value
                    displayText = formatCents(cents)
                }
        }
        .padding(12)
        .background(Color.black.opacity(0.3))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.white.opacity(0.2), lineWidth: 1))
    }
}

// MARK: - Form Field
struct FormField<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white.opacity(0.9))
            content
        }
    }
}

// MARK: - Custom Text Field Style
struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(12)
            .background(Color.black.opacity(0.3))
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.white.opacity(0.2), lineWidth: 1))
            .foregroundColor(.white)
    }
}

// MARK: - Settings View
struct SettingsView: View {
    @EnvironmentObject var settings: AppSettings
    @EnvironmentObject var store: SubscriptionStore
    @Environment(\.dismiss) private var dismiss
    @State private var showMoreApps = false

    private let notificationHours = Array(5...22)  // 5 AM to 10 PM
    private let dayOptions = [1, 2, 3, 5, 7]

    var body: some View {
        NavigationView {
            ZStack {
                Theme.backgroundGradient.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 24) {
                        // Currency Section
                        SettingsSection(title: "Currency") {
                            Picker("", selection: $settings.currency) {
                                ForEach(Currency.allCases) { currency in
                                    Text(currency.displayName).tag(currency)
                                }
                            }
                            .pickerStyle(.menu)
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(Color.black.opacity(0.3))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .tint(.white)
                        }

                        // Notification Time Section
                        SettingsSection(title: "Notification Time") {
                            Picker("", selection: $settings.notificationHour) {
                                ForEach(notificationHours, id: \.self) { hour in
                                    Text(formatHour(hour)).tag(hour)
                                }
                            }
                            .pickerStyle(.menu)
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(Color.black.opacity(0.3))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .tint(.white)
                        }

                        // Days Before Reminder Section
                        SettingsSection(title: "Reminder Days Before") {
                            Picker("", selection: $settings.notificationDaysBefore) {
                                ForEach(dayOptions, id: \.self) { days in
                                    Text("\(days) day\(days == 1 ? "" : "s") before").tag(days)
                                }
                            }
                            .pickerStyle(.menu)
                            .frame(maxWidth: .infinity)
                            .padding(12)
                            .background(Color.black.opacity(0.3))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .tint(.white)

                            Text("You'll also get a reminder on the due date")
                                .font(.system(size: 12))
                                .foregroundColor(Theme.textMuted)
                                .padding(.top, 4)
                        }

                        // Apply to existing subscriptions note
                        VStack(spacing: 8) {
                            Button(action: rescheduleAllNotifications) {
                                Text("Apply to Existing Subscriptions")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(Theme.accentOrange)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(Theme.accentOrange.opacity(0.15))
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.accentOrange.opacity(0.3), lineWidth: 1))
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            Text("Updates notification schedule for all subscriptions")
                                .font(.system(size: 11))
                                .foregroundColor(Theme.textMuted)
                        }
                        .padding(.top, 8)

                        // WBI Marketing Section
                        SettingsSection(title: "Wheel Barrow Industries") {
                            WBISettingsButtons(showMoreApps: $showMoreApps)
                        }

                    }
                    .padding(24)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(Theme.accentOrange)
                }
            }
            .toolbarBackground(Theme.backgroundGreenLight, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .sheet(isPresented: $showMoreApps) {
                WBIAppListView()
            }
        }
    }

    private func formatHour(_ hour: Int) -> String {
        let period = hour >= 12 ? "PM" : "AM"
        let displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour)
        return "\(displayHour):00 \(period)"
    }

    private func rescheduleAllNotifications() {
        NotificationManager.shared.rescheduleAllNotifications(for: store.subscriptions)
    }
}

// MARK: - Settings Section
struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Theme.accentOrange)
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.cardGradient)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.cardBorder, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// =============================================================================
// MARK: - PREVIEWS
// =============================================================================

#Preview("Main App") {
    ContentView()
        .environmentObject(SubscriptionStore())
}
