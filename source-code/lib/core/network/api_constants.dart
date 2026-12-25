class ApiConstants {
  static const String baseUrl = 'https://massaar.alwaysdata.net/api/v1';

// Authentication
static const String authLogin = '/auth/login';
static const String authMe = '/auth/me';//جلب بيانات الموظف الحالي 
static const String authLogout = '/auth/logout';

 // Citizens
  static const String citizens = '/citizens';
  static const String citizenSearch = '/citizens/search';

  static String citizenDetails(int id) =>
      '/citizens/$id';

  static String citizenTransactions(int id) =>
      '/citizens/$id/transactions';

  // Departments
  static const String departments = '/departments';

  // Transaction Types
  static const String transactionTypes = '/transaction-types';

  // Transactions
  static const String transactions = '/transactions';

  static String transactionDetails(int id) =>
      '/transactions/$id';

  static String resumeTransaction(int id) =>
      '/transactions/$id/resume';

  static String deliverTransaction(int id) =>
      '/transactions/$id/deliver';




}