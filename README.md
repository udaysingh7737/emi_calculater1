# EMI Calculator

A responsive Flutter application for calculating Equated Monthly Installments (EMI), viewing principal vs. interest breakdowns, and exploring prepayment strategies to reduce total interest and loan tenure.

## Features

- **Loan Presets**: Quick-start configurations for **Personal** (`₹3,00,000`, `12%`, `3 yrs`), **Car** (`₹8,00,000`, `9.5%`, `5 yrs`), and **Home** (`₹30,00,000`, `8.5%`, `20 yrs`) loans.
- **Interactive Inputs & Validation**: Synchronized text inputs and sliders with Indian Rupee (`₹`) formatting and lakh/crore grouping:
  - Loan amount: `₹1,000` to `₹1,00,00,000`
  - Interest rate: `0%` to `36%` p.a.
  - Tenure: `1` to `30` years or `1` to `360` months (switchable unit)
- **EMI & Payment Breakdown**: Displays monthly EMI, principal, total interest, total payable, and principal-to-interest share, plus a built-in formula reference dialog.
- **Prepayment Savings Tips**: Simulates and ranks strategies that save more than `₹500`:
  - Paying one extra EMI every year
  - Stepping up EMI by `5%` every year
  - Paying `₹1,000` extra every month

## Project Structure

```text
lib/
├── main.dart                     # App entry point and light theme configuration
├── core/
│   ├── app_theme.dart            # Color palette and Material theme
│   └── format.dart               # Indian currency/number formatting, parsing, and Debouncer
└── emi/
    ├── cubit/
    │   └── emi_cubit.dart        # BLoC Cubit state management and live recalculation
    ├── domain/
    │   ├── emi_calculator.dart   # Pure Dart EMI, amortization, and prepayment calculations
    │   ├── loan_validator.dart   # Input parsing and range validation
    │   └── models.dart           # LoanInput, LoanPreset, AmortizationRow, EmiResult, SavingsTip
    └── ui/
        ├── emi_page.dart         # Responsive layout (phone, tablet, web) and formula dialog
        ├── loan_inputs.dart      # Preset cards, validated inputs, and sliders
        ├── result_section.dart   # Monthly EMI summary card and breakdown chart
        ├── tips_and_schedule.dart# Prepayment savings tips cards
        ├── illustrations.dart    # Custom-painted illustrations
        └── common.dart           # Shared UI widgets
```

## Tech Stack

- **Flutter** & **Dart** (SDK `^3.10.4`)
- **State Management**: [`flutter_bloc`](https://pub.dev/packages/flutter_bloc) (`^9.1.2`)
- **Linting**: `flutter_lints` (`^6.0.0`)
- **Target Platforms**: Android, iOS, and Web

## Getting Started

1. **Install dependencies**

   ```bash
   flutter pub get
   ```

2. **Run the app**

   ```bash
   flutter run
   ```

3. **Run static analysis**

   ```bash
   flutter analyze
   ```
