//
//  ActivityView.swift
//  Velora
//
//  Created by Nika Metreveli on 12/14/26.
//

import SwiftUI

struct ActivityView: View {

    let transactions: [BankTransaction]

    @State private var searchText = ""
    @State private var selectedFilter: ActivityFilter = .all
    @State private var selectedCategory: TransactionCategory?
    @State private var selectedCard: CardStyle?
    @State private var selectedTransaction: BankTransaction?

    private enum ActivityFilter: String, CaseIterable {
        case all = "All"
        case income = "Income"
        case expenses = "Expenses"
    }

    // MARK: - Filtered Transactions

    private var filteredTransactions: [BankTransaction] {

        transactions.filter { transaction in

            let matchesSearch =
                searchText.isEmpty ||
                transaction.merchant.localizedCaseInsensitiveContains(searchText) ||
                transaction.category.rawValue.localizedCaseInsensitiveContains(searchText)

            let matchesDirection: Bool

            switch selectedFilter {

            case .all:
                matchesDirection = true

            case .income:
                matchesDirection = transaction.direction == .incoming

            case .expenses:
                matchesDirection = transaction.direction == .outgoing
            }

            let matchesCategory =
                selectedCategory == nil ||
                transaction.category == selectedCategory

            let matchesCard =
                selectedCard == nil ||
                transaction.cardStyle == selectedCard

            return matchesSearch &&
                   matchesDirection &&
                   matchesCategory &&
                   matchesCard
        }
        .sorted { $0.date > $1.date }
    }

    // MARK: - Date Grouping

    private var groupedTransactions: [Date: [BankTransaction]] {

        Dictionary(grouping: filteredTransactions) { transaction in

            Calendar.current.startOfDay(for: transaction.date)
        }
    }

    private var sortedDates: [Date] {

        groupedTransactions.keys.sorted(by: >)
    }

    // MARK: - Body

    var body: some View {

        ZStack {

            AmbientBackground()

            ScrollView {

                VStack(alignment: .leading, spacing: 24) {

                    header

                    searchBar

                    directionFilters

                    additionalFilters

                    if filteredTransactions.isEmpty {

                        emptyState

                    } else {

                        transactionList
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
        }
        .sheet(item: $selectedTransaction) { transaction in

            TransactionDetailView(transaction: transaction)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    // MARK: - Header

    private var header: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("Activity")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(AppColors.primaryText)

            Text("Keep track of every movement.")
                .font(.system(size: 14))
                .foregroundStyle(
                    AppColors.primaryText.opacity(0.5)
                )
        }
    }

    // MARK: - Search Bar

    private var searchBar: some View {

        HStack(spacing: 12) {

            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppColors.lavender)

            TextField(
                "Search transactions...",
                text: $searchText
            )
            .foregroundStyle(AppColors.primaryText)

            if !searchText.isEmpty {

                Button {
                    searchText = ""
                } label: {

                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(
                            AppColors.primaryText.opacity(0.4)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear search")
            }
        }
        .padding(16)
        .background {

            RoundedRectangle(cornerRadius: 18)
                .fill(AppColors.surface.opacity(0.65))
        }
        .overlay {

            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(
                    Color.white.opacity(0.12),
                    lineWidth: 1
                )
        }
    }

    // MARK: - Direction Filters

    private var directionFilters: some View {

        HStack(spacing: 10) {

            ForEach(ActivityFilter.allCases, id: \.self) { filter in

                Button {

                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedFilter = filter
                    }

                } label: {

                    Text(filter.rawValue)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(
                            selectedFilter == filter
                                ? AppColors.lavender
                                : AppColors.primaryText.opacity(0.5)
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background {

                            Capsule()
                                .fill(
                                    selectedFilter == filter
                                        ? AppColors.violet.opacity(0.22)
                                        : AppColors.surface.opacity(0.5)
                                )
                        }
                        .overlay {

                            Capsule()
                                .strokeBorder(
                                    selectedFilter == filter
                                        ? AppColors.lavender.opacity(0.4)
                                        : Color.white.opacity(0.08),
                                    lineWidth: 1
                                )
                        }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(
                    selectedFilter == filter ? .isSelected : []
                )
            }
        }
    }

    // MARK: - Additional Filters

    private var additionalFilters: some View {

        HStack(spacing: 12) {

            Menu {

                Button("All categories") {
                    selectedCategory = nil
                }

                ForEach(
                    TransactionCategory.allCases,
                    id: \.self
                ) { category in

                    Button(category.rawValue) {
                        selectedCategory = category
                    }
                }

            } label: {

                filterLabel(
                    title: selectedCategory?.rawValue
                        ?? "All categories",
                    icon: "line.3.horizontal.decrease"
                )
            }

            Menu {

                Button("All cards") {
                    selectedCard = nil
                }

                ForEach(
                    CardStyle.allCases,
                    id: \.self
                ) { style in

                    Button(style.rawValue) {
                        selectedCard = style
                    }
                }

            } label: {

                filterLabel(
                    title: selectedCard?.rawValue
                        ?? "All cards",
                    icon: "creditcard"
                )
            }
        }
    }

    private func filterLabel(
        title: String,
        icon: String
    ) -> some View {

        HStack(spacing: 8) {

            Image(systemName: icon)

            Text(title)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Spacer(minLength: 0)

            Image(systemName: "chevron.down")
                .font(.system(size: 10))
        }
        .font(.system(size: 12, weight: .medium))
        .foregroundStyle(AppColors.lavender)
        .padding(12)
        .background {

            RoundedRectangle(cornerRadius: 12)
                .fill(AppColors.surface.opacity(0.6))
        }
    }

    // MARK: - Transaction List

    private var transactionList: some View {

        LazyVStack(alignment: .leading, spacing: 20) {

            ForEach(sortedDates, id: \.self) { date in

                if let dailyTransactions = groupedTransactions[date] {

                    VStack(alignment: .leading, spacing: 12) {

                        Text(dateTitle(for: date))
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(
                                AppColors.primaryText.opacity(0.5)
                            )

                        VStack(spacing: 6) {

                            ForEach(dailyTransactions) { transaction in

                                Button {

                                    selectedTransaction = transaction

                                } label: {

                                    TransactionRow(
                                        transaction: transaction
                                    )
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)

                                if transaction.id != dailyTransactions.last?.id {
                                    Divider()
                                }
                            }
                        }
                        .padding(16)
                        .background {

                            RoundedRectangle(cornerRadius: 22)
                                .fill(AppColors.surface.opacity(0.55))
                        }
                        .overlay {

                            RoundedRectangle(cornerRadius: 22)
                                .strokeBorder(
                                    Color.white.opacity(0.10),
                                    lineWidth: 1
                                )
                        }
                    }
                }
            }
        }
    }

    // MARK: - Date Titles

    private func dateTitle(for date: Date) -> String {

        if Calendar.current.isDateInToday(date) {
            return "Today"
        }

        if Calendar.current.isDateInYesterday(date) {
            return "Yesterday"
        }

        return date.formatted(
            .dateTime.month(.wide).day().year()
        )
    }

    // MARK: - Empty State

    private var emptyState: some View {

        VStack(spacing: 14) {

            Image(systemName: "magnifyingglass")
                .font(.system(size: 36))
                .foregroundStyle(AppColors.lavender)

            Text("No transactions found")
                .font(.headline)
                .foregroundStyle(AppColors.primaryText)

            Text("Try changing your search or filters.")
                .font(.system(size: 13))
                .foregroundStyle(
                    AppColors.primaryText.opacity(0.5)
                )

            Button("Reset filters") {

                searchText = ""
                selectedFilter = .all
                selectedCategory = nil
                selectedCard = nil
            }
            .foregroundStyle(AppColors.lavender)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

#Preview {
    ActivityView(
        transactions: BankTransaction.samples
    )
    .preferredColorScheme(.dark)
}
