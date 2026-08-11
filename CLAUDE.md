# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

iOS app that fetches broker commission totals from the Tinkoff Invest REST API and displays them grouped by account. UI is in Russian.

## Build & Run

Open `TinkoffCommissions.xcodeproj` in Xcode and run the `TinkoffInvest` scheme. No package manager dependencies — pure Swift/SwiftUI.

## API Token

The Bearer token in `API.swift` (`headers`) must be replaced with a real Tinkoff Open API token before the app will return data. It is currently a placeholder string.

## Architecture

MVVM + Combine, single screen.

- **`TinkoffInvestApp`** — app entry point, creates `DataProviderImpl` and `MainViewModel` as `@StateObject`, injects into `MainView`.
- **`API`** (enum) — builds `URLRequest` for two endpoints: `GetAccounts` and `GetOperations`. All calls are POST to `tinkoff.public.invest.api.contract.v1`.
- **`DataProviderImpl`** — wraps `URLSession` with Combine publishers; decodes JSON into `AccountsPayload` / `OperationsPayload`.
- **`MainViewModel`** — exposes a `PassthroughSubject` (`update`) as the single input. On trigger: fetches accounts, then fans out with `MergeMany` to fetch operations for each account in parallel, maps results to `[CommissionSummary]`.
- **`CommissionSummary`** — computed from `[Operation]`; filters operations where `operationType` contains `"FEE"`, sums `payment.units` (string→Double) per currency.
- **`MainView`** — calls `viewModel.update.send()` on appear and on button tap; shows loading/error text until data arrives.

## Key Data Flow Notes

- `Operation.payment.units` is a String (not a numeric type) — parsed via `NumberFormatter` in `CommissionSummary`.
- Commission detection relies on `operationType.contains("FEE")`.
- The `Response<Payload>` generic struct exists in `Response.swift` but is currently unused; direct payload structs (`AccountsPayload`, `OperationsPayload`) are decoded instead.
