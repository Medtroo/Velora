//
//  PaymentsSheet.swift
//  Velora
//
//  Created by Nika Metreveli on 12/14/26.
//

import SwiftUI

enum PaymentAction: String {

    case send = "Send Money"
    case topUp = "Top Up"
}

struct PaymentRequest: Identifiable {

    let id = UUID()

    let action: PaymentAction
    let card: BankCard
}

struct PaymentSheet: View {

    let action: PaymentAction
    let card: BankCard

    let onSubmit: (String, Int) -> String?

    @State private var amountText = ""
    @State private var recipient = ""
    @State private var errorMessage: String?

    @Environment(\.dismiss)
    private var dismiss

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 24) {

                // MARK: - Header

                HStack {

                    Text(action.rawValue)
                        .font(.system(size: 28, weight: .bold))

                    Spacer()

                    Button {
                        dismiss()
                    } label: {

                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .semibold))
                            .frame(width: 40, height: 40)
                            .background(
                                Circle().fill(.ultraThinMaterial)
                            )
                    }
                    .buttonStyle(.plain)
                }

                // MARK: - Payment Icon

                Image(
                    systemName: action == .send
                        ? "arrow.up.right"
                        : "plus"
                )
                .font(.system(size: 32, weight: .medium))
                .foregroundStyle(AppColors.lavender)
                .frame(width: 84, height: 84)
                .background {

                    Circle()
                        .fill(AppColors.violet.opacity(0.18))
                }
                .frame(maxWidth: .infinity)

                // MARK: - Recipient

                if action == .send {

                    VStack(alignment: .leading, spacing: 10) {

                        Text("RECIPIENT")
                            .font(.system(size: 10))
                            .tracking(2)
                            .foregroundStyle(AppColors.lavender)

                        TextField(
                            "Enter recipient name",
                            text: $recipient
                        )
                        .padding(16)
                        .background {

                            RoundedRectangle(cornerRadius: 16)
                                .fill(AppColors.surface)
                        }
                    }
                }

                // MARK: - Amount

                VStack(alignment: .leading, spacing: 10) {

                    Text("AMOUNT")
                        .font(.system(size: 10))
                        .tracking(2)
                        .foregroundStyle(AppColors.lavender)

                    HStack(spacing: 10) {

                        Text("$")
                            .foregroundStyle(AppColors.lavender)

                        TextField("0.00", text: $amountText)
                            .keyboardType(.decimalPad)

                        Text("USD")
                            .font(.system(size: 12))
                            .foregroundStyle(
                                AppColors.primaryText.opacity(0.5)
                            )
                    }
                    .font(.system(size: 36, weight: .medium))
                    .padding(20)
                    .background {

                        RoundedRectangle(cornerRadius: 20)
                            .fill(AppColors.surface)
                    }
                }

                // MARK: - Selected Card

                HStack(spacing: 14) {

                    RoundedRectangle(cornerRadius: 8)
                        .fill(
                            LinearGradient(
                                colors: card.style.backgroundColors,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 60, height: 38)
                        .overlay {

                            Text("velora.")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(card.style.textColor)
                        }

                    VStack(alignment: .leading, spacing: 5) {

                        Text(card.cardName)
                            .font(.system(size: 15, weight: .medium))

                        Text("•••• \(card.lastFourDigits)")
                            .font(.system(size: 12))
                            .foregroundStyle(
                                AppColors.primaryText.opacity(0.5)
                            )
                    }

                    Spacer()

                    Image(
                        systemName: card.isFrozen
                            ? "snowflake"
                            : "checkmark.circle.fill"
                    )
                    .foregroundStyle(
                        card.isFrozen
                            ? Color.cyan
                            : AppColors.positive
                    )
                }
                .padding(16)
                .background {

                    RoundedRectangle(cornerRadius: 18)
                        .fill(AppColors.surface.opacity(0.7))
                }

                // MARK: - Validation Error

                if let errorMessage {

                    Label(
                        errorMessage,
                        systemImage: "exclamationmark.circle"
                    )
                    .font(.system(size: 13))
                    .foregroundStyle(Color.red.opacity(0.85))
                }

                // MARK: - Confirm Button

                Button {
                    submitPayment()
                } label: {

                    Text(
                        action == .send
                            ? "Confirm Transfer"
                            : "Confirm Top Up"
                    )
                    .font(.system(size: 16, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background {

                        RoundedRectangle(cornerRadius: 20)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        AppColors.cobalt,
                                        AppColors.violet
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    }
                }
                .buttonStyle(.plain)

                Text("SIMULATED TRANSACTION")
                    .font(.system(size: 10))
                    .tracking(2)
                    .foregroundStyle(
                        AppColors.primaryText.opacity(0.4)
                    )
                    .frame(maxWidth: .infinity)
            }
            .padding(24)
        }
        .scrollDismissesKeyboard(.interactively)
        .foregroundStyle(AppColors.primaryText)
        .background(AppColors.background.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }

    // MARK: - Amount Conversion

    private func parseAmount() -> Int? {

        let normalized = amountText
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: ".")

        guard normalized.range(
            of: #"^[0-9]{1,5}(\.[0-9]{1,2})?$"#,
            options: .regularExpression
        ) != nil else {
            return nil
        }

        let parts = normalized.split(separator: ".")

        guard let dollars = Int(parts[0]) else {
            return nil
        }

        let fractional = parts.count == 2
            ? String(parts[1])
            : ""

        let cents = Int(
            (fractional + "00").prefix(2)
        ) ?? 0

        let total = dollars * 100 + cents

        guard (1...1_000_000).contains(total) else {
            return nil
        }

        return total
    }

    // MARK: - Submit Payment

    private func submitPayment() {

        errorMessage = nil

        let cleanRecipient = recipient.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        if action == .send && cleanRecipient.isEmpty {

            errorMessage = "Please enter a recipient."
            return
        }

        guard let cents = parseAmount() else {

            errorMessage = "Enter an amount between $0.01 and $10,000, with no more than two decimal places."
            return
        }

        if let error = onSubmit(cleanRecipient, cents) {

            errorMessage = error

        } else {

            dismiss()
        }
    }
}

#Preview {
    PaymentSheet(
        action: .send,
        card: BankCard(
            cardholder: "NIKA M.",
            lastFourDigits: "4821",
            expirationDate: "09/29",
            style: .signature
        ),
        onSubmit: { _, _ in nil }
    )
}
