//
//  Analytics.swift
//  Velora
//
//  Created by Nika Metreveli on 12/14/26.
//

import SwiftUI
import Charts

struct AnalyticsView: View {

    let transactions: [BankTransaction]

    @State private var period: AnalyticsPeriod = .week
    @State private var selectedDate: Date?

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    // MARK: - Analytics Models

    private enum AnalyticsPeriod: Int, CaseIterable {

        case week = 7
        case month = 30

        var title: String {
            "Last \(rawValue) days"
        }
    }

    private struct DailyFlow: Identifiable {

        var id: Date { date }

        let date: Date
        let incoming: Decimal
        let outgoing: Decimal
    }

    private struct CategoryTotal: Identifiable {

        var id: String { category.rawValue }

        let category: TransactionCategory
        let amount: Decimal
    }

    // MARK: - Financial Calculations

    private var filteredTransactions: [BankTransaction] {

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)

        let startDate = calendar.date(
            byAdding: .day,
            value: -(period.rawValue - 1),
            to: today
        ) ?? today

        return transactions.filter {
            $0.date >= startDate &&
            $0.date <= Date.now
        }
    }

    private var totalIncoming: Decimal {

        filteredTransactions
            .filter { $0.direction == .incoming }
            .reduce(Decimal.zero) {
                $0 + Decimal($1.amountInCents)
            }
    }

    private var totalOutgoing: Decimal {

        filteredTransactions
            .filter { $0.direction == .outgoing }
            .reduce(Decimal.zero) {
                $0 + Decimal($1.amountInCents)
            }
    }

    private var netCashFlow: Decimal {
        totalIncoming - totalOutgoing
    }

    // MARK: - Daily Chart Data

    private var dailyFlows: [DailyFlow] {

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)

        let grouped = Dictionary(
            grouping: filteredTransactions
        ) { transaction in

            calendar.startOfDay(for: transaction.date)
        }

        return (0..<period.rawValue)
            .reversed()
            .compactMap { offset -> DailyFlow? in

                guard let date = calendar.date(
                    byAdding: .day,
                    value: -offset,
                    to: today
                ) else {
                    return nil
                }

                let dailyTransactions = grouped[date] ?? []

                let incoming = dailyTransactions
                    .filter { $0.direction == .incoming }
                    .reduce(Decimal.zero) {
                        $0 + Decimal($1.amountInCents)
                    }

                let outgoing = dailyTransactions
                    .filter { $0.direction == .outgoing }
                    .reduce(Decimal.zero) {
                        $0 + Decimal($1.amountInCents)
                    }

                return DailyFlow(
                    date: date,
                    incoming: incoming,
                    outgoing: outgoing
                )
            }
    }

    private var selectedFlow: DailyFlow? {

        if let selectedDate {

            return dailyFlows.first {
                Calendar.current.isDate(
                    $0.date,
                    inSameDayAs: selectedDate
                )
            }
        }

        return dailyFlows.last
    }

    // MARK: - Category Calculations

    private var categoryTotals: [CategoryTotal] {

        let expenses = filteredTransactions.filter {
            $0.direction == .outgoing
        }

        return TransactionCategory.allCases
            .map { category in

                let total = expenses
                    .filter { $0.category == category }
                    .reduce(Decimal.zero) {
                        $0 + Decimal($1.amountInCents)
                    }

                return CategoryTotal(
                    category: category,
                    amount: total
                )
            }
            .filter { $0.amount > 0 }
            .sorted { $0.amount > $1.amount }
    }

    // MARK: - Main Body

    var body: some View {

        ZStack {

            AmbientBackground()

            ScrollView {

                VStack(alignment: .leading, spacing: 24) {

                    header

                    periodPicker

                    summaryCards

                    cashFlowChart

                    spendingBreakdown
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
        }
        .onChange(of: period) { _, _ in
            selectedDate = nil
        }
    }

    // MARK: - Header

    private var header: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("Analytics")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(AppColors.primaryText)

            Text("Insights from your recorded demo transactions.")
                .font(.system(size: 14))
                .foregroundStyle(
                    AppColors.primaryText.opacity(0.5)
                )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Period Picker

    private var periodPicker: some View {

        Picker("Time period", selection: $period) {

            ForEach(AnalyticsPeriod.allCases, id: \.self) { item in

                Text(item.title)
                    .tag(item)
            }
        }
        .pickerStyle(.segmented)
    }

    // MARK: - Financial Summary

    private var summaryCards: some View {

        VStack(spacing: 12) {

            HStack(spacing: 12) {

                summaryCard(
                    title: "Money in",
                    amount: totalIncoming,
                    icon: "arrow.down.left",
                    color: AppColors.positive
                )

                summaryCard(
                    title: "Money out",
                    amount: totalOutgoing,
                    icon: "arrow.up.right",
                    color: AppColors.lavender
                )
            }

            HStack {

                Text("Net cash flow")
                    .font(.system(size: 13))
                    .foregroundStyle(
                        AppColors.primaryText.opacity(0.6)
                    )

                Spacer()

                Text(currency(netCashFlow))
                    .font(.system(size: 17, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(
                        netCashFlow >= 0
                            ? AppColors.positive
                            : Color.red
                    )
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(AppColors.surface.opacity(0.55))
            )
        }
    }

    private func summaryCard(
        title: String,
        amount: Decimal,
        icon: String,
        color: Color
    ) -> some View {

        VStack(alignment: .leading, spacing: 12) {

            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundStyle(color)

            Text(title)
                .font(.system(size: 12))
                .foregroundStyle(
                    AppColors.primaryText.opacity(0.55)
                )

            Text(currency(amount))
                .font(.system(size: 23, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(

            RoundedRectangle(cornerRadius: 22)
                .fill(AppColors.surface.opacity(0.65))
        )
        .overlay {

            RoundedRectangle(cornerRadius: 22)
                .strokeBorder(
                    color.opacity(0.2),
                    lineWidth: 1
                )
        }
    }

    // MARK: - Cash Flow Chart

    private var cashFlowChart: some View {

        VStack(alignment: .leading, spacing: 20) {
            
            Text("Cash flow")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)
            
            if filteredTransactions.isEmpty {
                
                VStack(spacing: 12) {
                    
                    Image(systemName: "chart.bar")
                        .font(.system(size: 32))
                        .foregroundStyle(AppColors.lavender)
                    
                    Text("No transactions")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(AppColors.primaryText)
                    
                    Text("Your cash flow will appear here.")
                        .font(.system(size: 13))
                        .foregroundStyle(
                            AppColors.primaryText.opacity(0.5)
                        )
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 35)
                
            } else {
                
                Chart(dailyFlows) { flow in
                    
                    BarMark(
                        x: .value(
                            "Day",
                            flow.date,
                            unit: .day
                        ),
                        y: .value(
                            "USD",
                            chartValue(flow.incoming)
                        )
                    )
                    .foregroundStyle(AppColors.positive)
                    .position(
                        by: .value("Type", "Money in")
                    )
                    .cornerRadius(3)
                    
                    BarMark(
                        x: .value(
                            "Day",
                            flow.date,
                            unit: .day
                        ),
                        y: .value(
                            "USD",
                            chartValue(flow.outgoing)
                        )
                    )
                    .foregroundStyle(AppColors.lavender)
                    .position(
                        by: .value("Type", "Money out")
                    )
                    .cornerRadius(3)
                }
                .frame(height: 220)
                .chartXSelection(value: $selectedDate)
                .chartXAxis {
                    
                    AxisMarks(
                        values: .automatic(desiredCount: 5)
                    ) { _ in
                        
                        AxisGridLine()
                        AxisValueLabel(
                            format: .dateTime.month(.abbreviated).day()
                        )
                    }
                }
                .animation(
                    reduceMotion ? nil : .easeInOut(duration: 0.3),
                    value: period
                )
                
                HStack(spacing: 20) {
                    
                    legendItem(
                        title: "Money in",
                        color: AppColors.positive
                    )
                    
                    legendItem(
                        title: "Money out",
                        color: AppColors.lavender
                    )
                }
                .frame(maxWidth: .infinity)
                
                if let flow = selectedFlow {
                    
                    Divider()
                    
                    Text(
                        flow.date,
                        format: .dateTime.month(.wide).day()
                    )
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(AppColors.primaryText)
                    
                    HStack {
                        
                        Text("+" + currency(flow.incoming))
                            .foregroundStyle(AppColors.positive)
                        
                        Spacer()
                        
                        Text("−" + currency(flow.outgoing))
                            .foregroundStyle(AppColors.lavender)
                    }
                    .font(.system(size: 14, weight: .medium))
                    .monospacedDigit()
                }
            }
        }
        .padding(18)
        .background(

            RoundedRectangle(cornerRadius: 24)
                .fill(AppColors.surface.opacity(0.65))
        )
        .overlay {

            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(
                    Color.white.opacity(0.1),
                    lineWidth: 1
                )
        }
    }

    // MARK: - Spending Breakdown

    private var spendingBreakdown: some View {

        VStack(alignment: .leading, spacing: 20) {

            Text("Spending breakdown")
                .font(.system(size: 21, weight: .semibold))
                .foregroundStyle(AppColors.primaryText)

            if categoryTotals.isEmpty {

                Text("No outgoing transactions in this period.")
                    .font(.system(size: 14))
                    .foregroundStyle(
                        AppColors.primaryText.opacity(0.5)
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 30)

            } else {

                Chart(categoryTotals) { item in

                    SectorMark(
                        angle: .value(
                            "Spending",
                            chartValue(item.amount)
                        ),
                        innerRadius: .ratio(0.72),
                        angularInset: 2
                    )
                    .cornerRadius(5)
                    .foregroundStyle(
                        categoryColor(item.category)
                    )
                }
                .chartLegend(.hidden)
                .frame(height: 230)
                .overlay {

                    VStack(spacing: 6) {

                        Text("TOTAL SPENT")
                            .font(.system(size: 10))
                            .tracking(2)
                            .foregroundStyle(
                                AppColors.primaryText.opacity(0.5)
                            )

                        Text(currency(totalOutgoing))
                            .font(.system(size: 23, weight: .semibold))
                            .monospacedDigit()
                            .foregroundStyle(AppColors.primaryText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                    }
                    .frame(maxWidth: 145)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                }

                ForEach(categoryTotals) { item in

                    categoryRow(item)
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(

            RoundedRectangle(cornerRadius: 24)
                .fill(AppColors.surface.opacity(0.55))
        )
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(
                    Color.white.opacity(0.10),
                    lineWidth: 1
                )
        }
        }
    private func categoryRow(
        _ item: CategoryTotal
    ) -> some View {

        VStack(alignment: .leading, spacing: 10) {

            HStack(spacing: 10) {

                Circle()
                    .fill(categoryColor(item.category))
                    .frame(width: 9, height: 9)

                Text(item.category.rawValue)
                    .foregroundStyle(AppColors.primaryText)

                Spacer()

                Text(currency(item.amount))
                    .monospacedDigit()
                    .foregroundStyle(AppColors.primaryText)
            }
            .font(.system(size: 13, weight: .medium))

            ProgressView(
                value: chartValue(item.amount),
                total: chartValue(totalOutgoing)
            )
            .tint(categoryColor(item.category))
        }
    }

    // MARK: - Legend

    private func legendItem(
        title: String,
        color: Color
    ) -> some View {

        HStack(spacing: 6) {

            Circle()
                .fill(color)
                .frame(width: 8, height: 8)

            Text(title)
                .font(.system(size: 11))
                .foregroundStyle(
                    AppColors.primaryText.opacity(0.6)
                )
        }
    }

    // MARK: - Helpers

    private func currency(_ cents: Decimal) -> String {

        (cents / 100).formatted(
            .currency(code: "USD")
        )
    }

    private func chartValue(_ cents: Decimal) -> Double {

        NSDecimalNumber(
            decimal: cents / 100
        ).doubleValue
    }

    private func categoryColor(
        _ category: TransactionCategory
    ) -> Color {

        switch category {

        case .food:
            return .orange

        case .shopping:
            return AppColors.lavender

        case .transport:
            return .blue

        case .entertainment:
            return .pink

        case .income:
            return AppColors.positive

        case .transfer:
            return .cyan

        case .other:
            return .gray
        }
    }
}

#Preview {
    AnalyticsView(
        transactions: BankTransaction.samples
    )
    .preferredColorScheme(.dark)
}
