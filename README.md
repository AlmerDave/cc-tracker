# Credit Card Payment Tracker

A smart Flutter mobile app that simplifies credit card payment tracking and management using AI-powered transaction extraction.

## 📋 Overview

Credit Card Payment Tracker helps you stay on top of your credit card payments by automatically extracting transactions from statement screenshots and organizing them by cutoff periods (15th and 30th/31st of each month).

## ✨ Key Features

- **📸 AI-Powered Extraction** - Upload your credit card statement screenshot and let Gemini AI automatically extract all transactions
- **✏️ Manual Entry** - Add transactions manually when needed
- **📊 Payment Calculator** - Calculates total amount due for current cutoff period
- **⚠️ Unposted Item Review** - Review and approve each unposted transaction individually
- **🔄 Installment Monitoring** - Visual progress tracking for installment payments
- **📜 Payment History** - Complete history of all past payments by cutoff period
- **💾 Offline First** - All data stored locally, no internet required after extraction

## 🎯 Problem It Solves

Every cutoff period (15th and 30th), you need to manually track which credit card transactions you've already paid and which ones are still pending. This gets confusing when:
- You upload an old statement screenshot by mistake
- Transactions show as "unposted" and you're unsure if they'll hit the current cutoff
- Installments span multiple cutoffs
- You forget if you already paid a specific transaction in the last cutoff

**The Solution:**
This app automatically organizes your transactions, detects duplicates, helps you decide on unposted items, and maintains a complete payment history so you never lose track again.

## 🛠️ Built With

- **Flutter** - Cross-platform mobile framework
- **Gemini AI** - Google's AI for image-to-text extraction
- **Hive** - Fast, lightweight local database
- **Dart** - Programming language

## 📱 How It Works

1. **Upload Statement** - Take a screenshot of your credit card statement and upload it
2. **AI Extracts Data** - Gemini AI automatically reads and extracts all transactions
3. **Review & Edit** - Preview extracted data, edit if needed, and save
4. **Calculate Payment** - When cutoff arrives, app shows what you need to pay
5. **Approve Unposted** - Decide individually which unposted items to include
6. **Mark as Paid** - Record your payment and prepare for the next cutoff

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.0 or higher)
- Dart SDK
- Android Studio / VS Code
- Gemini API Key (**MUST HAVE**)

## 📖 Usage

### Adding Transactions
- **Via Screenshot:** Tap "Upload Statement" → Select image → Review extracted data → Save
- **Manually:** Tap "Add Manual Transaction" → Fill in details → Save

### Making a Payment
1. Tap "Calculate & Pay"
2. Review all transactions for current cutoff
3. Approve or exclude each unposted item
4. Review total amount
5. Tap "Mark as Paid"
6. Done! Ready for next cutoff

## 🗂️ Project Structure

```
lib/
├── models/          # Data models (Transaction, PaymentHistory)
├── services/        # Gemini API service, Hive service
├── screens/         # All app screens
├── widgets/         # Reusable UI components
└── utils/           # Helper functions, constants
```
**Note:** This app is designed for personal finance management. Always verify extracted transactions for accuracy before making payments.