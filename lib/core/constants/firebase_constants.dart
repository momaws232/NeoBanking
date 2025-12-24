/// Firebase Firestore Collection & Field Constants
class FirebaseConstants {
  FirebaseConstants._();

  // Collections
  static const String usersCollection = 'users';
  static const String cardsSubcollection = 'cards';
  static const String transactionsSubcollection = 'transactions';
  static const String budgetsSubcollection = 'budgets';
  static const String nationalIdLookupCollection = 'nationalIdLookup';

  // User Document Fields
  static const String fieldUid = 'uid';
  static const String fieldEmail = 'email';
  static const String fieldNationalId = 'nationalId';
  static const String fieldFullName = 'fullName';
  static const String fieldPhoneNumber = 'phoneNumber';
  static const String fieldProfileImageUrl = 'profileImageUrl';
  static const String fieldBalance = 'balance';
  static const String fieldIsAccountVerified = 'isAccountVerified';
  static const String fieldKycStatus = 'kycStatus';
  static const String fieldKycVerifiedAt = 'kycVerifiedAt';
  static const String fieldCreatedAt = 'createdAt';
  static const String fieldUpdatedAt = 'updatedAt';
  static const String fieldSettings = 'settings';

  // Card Document Fields
  static const String fieldCardId = 'cardId';
  static const String fieldCardType = 'cardType';
  static const String fieldCardNumber = 'cardNumber';
  static const String fieldLastFourDigits = 'lastFourDigits';
  static const String fieldCardholderName = 'cardholderName';
  static const String fieldExpiryDate = 'expiryDate';
  static const String fieldIsDefault = 'isDefault';
  static const String fieldIsActive = 'isActive';
  static const String fieldCardColor = 'cardColor';

  // Transaction Document Fields
  static const String fieldTransactionId = 'transactionId';
  static const String fieldType = 'type';
  static const String fieldCategory = 'category';
  static const String fieldAmount = 'amount';
  static const String fieldCurrency = 'currency';
  static const String fieldMerchantName = 'merchantName';
  static const String fieldMerchantLogo = 'merchantLogo';
  static const String fieldDescription = 'description';
  static const String fieldTimestamp = 'timestamp';
  static const String fieldStatus = 'status';

  // Budget Document Fields
  static const String fieldBudgetId = 'budgetId';
  static const String fieldLimitAmount = 'limitAmount';
  static const String fieldSpentAmount = 'spentAmount';
  static const String fieldPeriod = 'period';
  static const String fieldStartDate = 'startDate';
  static const String fieldEndDate = 'endDate';
  static const String fieldAlertThreshold = 'alertThreshold';

  // KYC Status Values
  static const String kycPending = 'pending';
  static const String kycVerifying = 'verifying';
  static const String kycVerified = 'verified';
  static const String kycRejected = 'rejected';

  // Transaction Types
  static const String transactionDebit = 'debit';
  static const String transactionCredit = 'credit';
  static const String transactionTransfer = 'transfer';

  // Card Types
  static const String cardTypeVisa = 'visa';
  static const String cardTypeMastercard = 'mastercard';
  static const String cardTypeMeeza = 'meeza';
}
