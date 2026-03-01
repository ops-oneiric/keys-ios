import SwiftUI

struct ComplianceView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    keyFiguresSection
                    federalUpdatesSection
                    taxProceduresSection
                    laborRegulationsSection
                }
                .padding()
            }
            .background(Theme.background)
            .navigationTitle("Compliance")
        }
    }

    // MARK: - Key Figures

    private var keyFiguresSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Key Figures — 2025", systemImage: "number.circle.fill")
                .font(.headline)
                .foregroundStyle(Theme.primary)

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(ComplianceData.keyFigures) { figure in
                    ComplianceTile(figure: figure)
                }
            }
        }
        .padding()
        .background(Theme.cardBackground, in: RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Federal Updates

    private var federalUpdatesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Federal Employment Law", systemImage: "building.columns.fill")
                .font(.headline)
                .foregroundStyle(Theme.primary)

            ForEach(ComplianceData.federalUpdates) { item in
                ComplianceUpdateRow(item: item)
            }
        }
        .padding()
        .background(Theme.cardBackground, in: RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Tax Procedures

    private var taxProceduresSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Tax Procedures & Wage Bases", systemImage: "doc.text.fill")
                .font(.headline)
                .foregroundStyle(Theme.primary)

            ForEach(ComplianceData.taxUpdates) { item in
                ComplianceUpdateRow(item: item)
            }
        }
        .padding()
        .background(Theme.cardBackground, in: RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Labor Regulations

    private var laborRegulationsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Labor Regulations", systemImage: "person.text.rectangle.fill")
                .font(.headline)
                .foregroundStyle(Theme.primary)

            ForEach(ComplianceData.laborRegulations) { item in
                ComplianceUpdateRow(item: item)
            }
        }
        .padding()
        .background(Theme.cardBackground, in: RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Subviews

struct ComplianceTile: View {
    let figure: ComplianceKeyFigure

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: figure.icon)
                .font(.title2)
                .foregroundStyle(figure.color)

            Text(figure.value)
                .font(.title3.weight(.bold).monospacedDigit())

            Text(figure.label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 8))
    }
}

struct ComplianceUpdateRow: View {
    let item: ComplianceUpdate

    @State private var expanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    expanded.toggle()
                }
            } label: {
                HStack(alignment: .top, spacing: 12) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(item.categoryColor)
                        .frame(width: 4)
                        .frame(height: 36)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.title)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.primary)
                            .multilineTextAlignment(.leading)
                        HStack(spacing: 8) {
                            Text(item.effectiveDate)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(item.category)
                                .font(.caption2)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(item.categoryColor.opacity(0.15), in: Capsule())
                                .foregroundStyle(item.categoryColor)
                        }
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .rotationEffect(.degrees(expanded ? 90 : 0))
                }
            }
            .buttonStyle(.plain)

            if expanded {
                Text(item.summary)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, 8)
                    .padding(.leading, 16)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Data Models

struct ComplianceKeyFigure: Identifiable {
    let id = UUID()
    let label: String
    let value: String
    let icon: String
    let color: Color
}

struct ComplianceUpdate: Identifiable {
    let id = UUID()
    let title: String
    let summary: String
    let effectiveDate: String
    let category: String
    let categoryColor: Color
}

// MARK: - Reference Data

enum ComplianceData {
    static let keyFigures: [ComplianceKeyFigure] = [
        ComplianceKeyFigure(
            label: "Federal Minimum Wage",
            value: "$7.25/hr",
            icon: "dollarsign.circle",
            color: .green
        ),
        ComplianceKeyFigure(
            label: "SS Wage Base",
            value: "$176,100",
            icon: "shield.checkered",
            color: Theme.primary
        ),
        ComplianceKeyFigure(
            label: "Medicare Add'l Threshold",
            value: "$200,000",
            icon: "cross.circle",
            color: .red
        ),
        ComplianceKeyFigure(
            label: "401(k) Elective Deferral",
            value: "$23,500",
            icon: "banknote",
            color: .orange
        ),
        ComplianceKeyFigure(
            label: "401(k) Catch-Up (50+)",
            value: "$7,500",
            icon: "plus.circle",
            color: .orange
        ),
        ComplianceKeyFigure(
            label: "FUTA Tax Rate",
            value: "6.0%",
            icon: "percent",
            color: .purple
        ),
        ComplianceKeyFigure(
            label: "FUTA Wage Base",
            value: "$7,000",
            icon: "chart.bar",
            color: .purple
        ),
        ComplianceKeyFigure(
            label: "HSA Self-Only",
            value: "$4,300",
            icon: "heart.circle",
            color: .pink
        ),
        ComplianceKeyFigure(
            label: "HSA Family",
            value: "$8,550",
            icon: "heart.circle.fill",
            color: .pink
        ),
    ]

    static let federalUpdates: [ComplianceUpdate] = [
        ComplianceUpdate(
            title: "Pregnant Workers Fairness Act (PWFA) — Final Rule",
            summary: "Requires employers with 15+ employees to provide reasonable accommodations for known limitations related to pregnancy, childbirth, or related medical conditions, unless it causes undue hardship. Final EEOC regulations took effect June 18, 2024 and remain in force for 2025.",
            effectiveDate: "Effective Jun 2024",
            category: "EEOC",
            categoryColor: .blue
        ),
        ComplianceUpdate(
            title: "FTC Non-Compete Ban — Stayed",
            summary: "The FTC's rule to ban most non-compete agreements nationwide was blocked by federal court rulings in 2024. The rule is not currently enforceable. Employers should continue monitoring state-level non-compete laws which vary widely.",
            effectiveDate: "Stayed Aug 2024",
            category: "FTC",
            categoryColor: .orange
        ),
        ComplianceUpdate(
            title: "DOL Overtime Salary Threshold — Vacated",
            summary: "The DOL's 2024 rule to raise the salary threshold for white-collar overtime exemptions was vacated by a federal court in November 2024. The salary threshold reverts to $35,568/year ($684/week) under the 2019 rule.",
            effectiveDate: "Vacated Nov 2024",
            category: "DOL / FLSA",
            categoryColor: .red
        ),
        ComplianceUpdate(
            title: "SECURE 2.0 Act — 2025 Provisions",
            summary: "Long-term part-time employees who have worked 500+ hours in two consecutive years must be eligible for 401(k) plans. New super catch-up contribution of $11,250 available for employees aged 60-63. Student loan matching by employers is now permitted.",
            effectiveDate: "Jan 1, 2025",
            category: "Retirement",
            categoryColor: .green
        ),
        ComplianceUpdate(
            title: "Form I-9 — Updated Version Required",
            summary: "Employers must use the current edition of Form I-9 (edition date 08/01/2023, rev. 01/03/2025) for all new hires. E-Verify participants may continue remote document examination under the alternative procedure authorized by DHS.",
            effectiveDate: "Ongoing",
            category: "USCIS",
            categoryColor: .teal
        ),
    ]

    static let taxUpdates: [ComplianceUpdate] = [
        ComplianceUpdate(
            title: "Social Security Wage Base Increase",
            summary: "The Social Security taxable wage base rises to $176,100 for 2025, up from $168,600 in 2024. The OASDI employee and employer tax rate remains 6.2% each (12.4% total).",
            effectiveDate: "Jan 1, 2025",
            category: "FICA",
            categoryColor: Theme.primary
        ),
        ComplianceUpdate(
            title: "Federal Income Tax Bracket Adjustments",
            summary: "IRS inflation-adjusted tax brackets for 2025: 10%, 12%, 22%, 24%, 32%, 35%, and 37%. Standard deduction rises to $15,000 (single) and $30,000 (married filing jointly). Payroll systems should reflect updated withholding tables from IRS Publication 15-T.",
            effectiveDate: "Jan 1, 2025",
            category: "IRS",
            categoryColor: .green
        ),
        ComplianceUpdate(
            title: "State Paid Leave Expansion",
            summary: "Several states enacted or expanded mandatory paid family and medical leave for 2025 including Delaware, Maine, Maryland, and Minnesota. Employers operating nationally should verify new withholding and contribution obligations in each state.",
            effectiveDate: "Various 2025",
            category: "State",
            categoryColor: .orange
        ),
        ComplianceUpdate(
            title: "Electronic W-2/1099 Filing Threshold",
            summary: "Under the updated IRS e-filing regulations, employers filing 10 or more information returns (W-2, 1099, etc.) in a calendar year must file electronically. This threshold applies for TY2024 returns filed in early 2025.",
            effectiveDate: "Jan 2025 filing",
            category: "IRS",
            categoryColor: .green
        ),
    ]

    static let laborRegulations: [ComplianceUpdate] = [
        ComplianceUpdate(
            title: "OSHA Workplace Violence Prevention (Proposed)",
            summary: "OSHA has proposed a rule requiring covered employers to develop and implement workplace violence prevention plans. While not yet final, employers in high-risk industries should begin assessing their policies proactively.",
            effectiveDate: "Proposed 2025",
            category: "OSHA",
            categoryColor: .red
        ),
        ComplianceUpdate(
            title: "NLRB Joint Employer Standard — In Flux",
            summary: "The 2023 NLRB joint employer rule was vacated by a federal court in March 2024. The prior 2020 standard (requiring substantial direct and immediate control) remains in effect. Further rulemaking or litigation is expected.",
            effectiveDate: "Ongoing",
            category: "NLRB",
            categoryColor: .purple
        ),
        ComplianceUpdate(
            title: "State Minimum Wage Increases",
            summary: "Over 20 states and numerous localities raised their minimum wage for 2025. Notable increases: California $16.50, New York $15.50–$16.50 (varies by region), Washington $16.66. Employers must comply with the highest applicable rate.",
            effectiveDate: "Jan 1, 2025",
            category: "Wage & Hour",
            categoryColor: .orange
        ),
        ComplianceUpdate(
            title: "Pay Transparency Laws Expanding",
            summary: "Additional states and cities now require employers to disclose pay ranges in job postings or upon applicant request. Illinois, Minnesota, Vermont, and Massachusetts join existing states like Colorado, California, New York, and Washington.",
            effectiveDate: "Various 2025",
            category: "State",
            categoryColor: .teal
        ),
        ComplianceUpdate(
            title: "EEO-1 Reporting — Component 1",
            summary: "Employers with 100+ employees (or 50+ for federal contractors) must submit EEO-1 Component 1 data annually. The 2024 data collection period typically opens mid-year 2025. Ensure demographic and job category data is accurate in HRIS systems.",
            effectiveDate: "Mid-2025",
            category: "EEOC",
            categoryColor: .blue
        ),
    ]
}
