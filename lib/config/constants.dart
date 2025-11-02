import 'package:flutter/material.dart';

class AppConstants {
  // App Info
  static const String appName = 'CC Tracker';
  static const String appTagline = 'Your Smart CC Assistant For Everyday Use';
  
  // Developer Pastel Theme - Dark Green Inspired

  static const Color primaryColor = Color(0xFF2E7D32);      // Forest Green
  static const Color secondaryColor = Color(0xFF4DB6AC);    // Teal Mist
  static const Color errorColor = Color(0xFFD32F2F);        // Brick Red
  static const Color surfaceColor = Color(0xFF1C1F24);      // Charcoal Surface
  static const Color backgroundColor = Color(0xFFF5F5F5);

  // Text Colors
  static const Color textPrimary = Color(0xFFE0E0E0);
  static const Color textSecondary = Color(0xFF9E9E9E);
  static const Color textHint = Color(0xFF757575);

  // Status Colors
  static const Color postedColor = Color(0xFF388E3C);       // Medium Green
  static const Color unpostedColor = Color(0xFFFBC02D);     // Warm Yellow
  static const Color paidColor = Color(0xFF81C784);         // Soft Green
  
  // Spacing
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;
  
  // Border Radius
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  
  // Font Sizes
  static const double fontSizeSmall = 12.0;
  static const double fontSizeMedium = 14.0;
  static const double fontSizeLarge = 16.0;
  static const double fontSizeXLarge = 20.0;
  static const double fontSizeXXLarge = 24.0;
  
  // Icon Sizes
  static const double iconSizeSmall = 20.0;
  static const double iconSizeMedium = 24.0;
  static const double iconSizeLarge = 32.0;
  
  // Animation Durations
  static const Duration splashDuration = Duration(seconds: 2);
  static const Duration animationDuration = Duration(milliseconds: 300);
  
  // Cutoff Configuration
  static const int cutoffDay1 = 1;
  static const int cutoffDay2 = 16;
  
  // Currency
  static const String currencySymbol = '₱';
  static const String currencyCode = 'PHP';
  
  // Date Formats
  static const String dateFormat = 'MMM dd, yyyy';
  static const String dateFormatShort = 'MMM dd';
  static const String dateFormatFull = 'MMMM dd, yyyy';
  
  // Image Upload
  static const int maxImageSizeMB = 10;
  static const List<String> allowedImageFormats = ['jpg', 'jpeg', 'png', 'webp'];
}

class AppStrings {
  // Splash Screen
  static const String loading = 'Loading...';
  
  // Home Screen
  static const String homeTitle = 'Payment Tracker';
  static const String currentCutoff = 'Current Cutoff';
  static const String totalToPay = 'Total to Pay';
  static const String postedTransactions = 'Posted Transactions';
  static const String unpostedTransactions = 'Unposted (Review Needed)';
  static const String quickStats = 'Quick Stats';
  static const String lastPayment = 'Last Payment';
  static const String nextCutoff = 'Next Cutoff';
  static const String totalTransactions = 'Total Transactions';
  
  // Buttons
  static const String uploadStatement = 'Upload Statement';
  static const String addManualTransaction = 'Add Manual Transaction';
  static const String calculateAndPay = 'Calculate & Pay';
  
  // Navigation
  static const String home = 'Home';
  static const String transactions = 'Transactions';
  static const String history = 'History';

  // Upload Screen
  static const String uploadTitle = 'Upload Statement';
  static const String selectImage = 'Select Image';
  static const String processing = 'Processing Statement';
  static const String extracting = 'Extracting data...';
  static const String scanningTransactions = 'Scanning transactions';
  static const String detectingDuplicates = 'Detecting duplicates';
  static const String almostDone = 'Almost done...';
  static const String pleaseWait = 'Please wait...';
  static const String reviewEdit = 'Review & Edit';
  static const String saveAll = 'Save All';
  static const String duplicatesFound = 'Duplicates Found';
  static const String alreadyExists = 'Already exists';
  static const String viewOriginal = 'View Original';
  static const String foundNew = 'Found new';
  static const String duplicatesSkipped = 'duplicates skipped';
  
  // Tips
  static const String tipChooseClear = '• Choose clear statement screenshot';
  static const String tipEnsureReadable = '• Ensure text is readable';
  static const String tipAiExtract = '• AI will extract transactions';
  
  // Errors
  static const String errorNoImage = 'No image selected';
  static const String errorProcessing = 'Error processing image';
  static const String errorApiKey = 'Gemini API key not configured';
  static const String errorExtraction = 'Failed to extract transactions';

  // Calculate & Pay Screen
  static const String calculatePayment = 'Calculate Payment';
  static const String cutoffPeriod = 'Cutoff Period';
  static const String postedTransactionsTitle = 'Posted Transactions';
  static const String unpostedItemsTitle = 'Unposted Items (Review Each)';
  static const String unpostedQuestion = 'Unposted - Include in payment?';
  static const String yes = 'Yes';
  static const String no = 'No';
  static const String decideLater = 'Decide Later';
  static const String subtotal = 'Subtotal';
  static const String totalToPayLabel = 'TOTAL TO PAY';
  static const String missedFromPrevious = 'missed from previous cutoff';
  static const String markAsPaid = 'Mark as Paid';
  static const String viewBreakdown = 'View Breakdown';
  
  // Confirmation Dialog
  static const String confirmPayment = 'Confirm Payment';
  static const String aboutToMarkPaid = 'You are about to mark as paid:';
  static const String postedTransactionsCount = 'posted transactions';
  static const String unpostedItemApproved = 'unposted item (approved)';
  static const String unpostedItemsApproved = 'unposted items (approved)';
  static const String unpostedItemExcluded = 'unposted item excluded';
  static const String unpostedItemsExcluded = 'unposted items excluded';
  static const String confirm = 'Confirm';
  static const String cancel = 'Cancel';
  
  // Success Screen
  static const String paymentRecorded = 'Payment Recorded!';
  static const String amountPaid = 'Amount Paid';
  static const String cutoff = 'Cutoff';
  static const String nextCutoffReady = 'Next cutoff ready';
  static const String viewReceipt = 'View Receipt';
  static const String backToHome = 'Back to Home';

  // Transactions Tab
  static const String allTransactions = 'All Transactions';
  static const String all = 'All';
  static const String posted = 'Posted';
  static const String unposted = 'Unposted';
  static const String paid = 'Paid';
  static const String unpaid = 'Unpaid';
  static const String sortBy = 'Sort';
  static const String newestFirst = 'Newest First';
  static const String oldestFirst = 'Oldest First';
  static const String highestAmount = 'Highest Amount';
  static const String lowestAmount = 'Lowest Amount';
  static const String searchTransactions = 'Search transactions...';
  static const String noTransactions = 'No transactions found';
  static const String addFirstTransaction = 'Add your first transaction to get started!';
  static const String swipeToDelete = 'Swipe left to delete';
  static const String deleteTransaction = 'Delete Transaction';
  static const String deleteConfirm = 'Are you sure you want to delete this transaction?';
  static const String delete = 'Delete';
  
  // History Tab
  static const String paymentHistory = 'Payment History';
  static const String paymentReceipt = 'Payment Receipt';
  static const String noPayments = 'No payments yet';
  static const String makeFirstPayment = 'Make your first payment to see history!';
  static const String viewDetails = 'View Details';
  static const String summary = 'Summary';
  static const String lastMonths = 'Last 3 months';
  static const String totalPaid = 'Total Paid';
  static const String totalTransactionsHistory = 'Total Transactions';
  static const String averagePerCutoff = 'Average per cutoff';
  static const String transactionsPaid = 'Transactions Paid';
  static const String breakdown = 'Breakdown';
  static const String postedItems = 'Posted items';
  static const String unpostedItems = 'Unposted items';
  static const String exportPdf = 'Export PDF';
  static const String share = 'Share';
  static const String close = 'Close';
  static const String paidOn = 'Paid on';
  static const String amount = 'Amount';
  static const String items = 'items';

}

class AppAnimations {
  // Lottie Animation Paths
  static const String robotProcessing = 'assets/animations/robot_processing.json';
}

class AppImages {
  static const String appIcon = 'assets/icons/icon_512.png';

  // Icon sizes for consistency
  static const double iconSizeSmall = 24.0;
  static const double iconSizeMedium = 32.0;
  static const double iconSizeLarge = 48.0;
}

class AppEmojis {
  static const String creditCard = '💳';
  static const String calendar = '📅';
  static const String money = '💰';
  static const String chart = '📊';
  static const String warning = '⚠️';
  static const String camera = '📸';
  static const String edit = '✏️';
  static const String calculate = '💵';
  static const String list = '📋';
  static const String hourglass = '⏳';
  static const String checkmark = '✅';
  static const String bell = '🔔';
}