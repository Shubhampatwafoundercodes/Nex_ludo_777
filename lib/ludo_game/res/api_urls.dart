class ApiUrls {
  // Current URL commented out:
  static const baseUrl = 'https://root.nexludo777.com/';

  // ludo_game_2026 socket URL:
  // static const baseUrl = 'https://ludoforalladmin.wingo4all.site/';
  static const apiVerifyUrl = '${baseUrl}api/';
  static const loginPasswordUrl = '${apiVerifyUrl}auth/login-password';
  static const registerUrl = '${apiVerifyUrl}auth/register';
  static const loginUrl = '${apiVerifyUrl}auth/login';
  static const verifyUrl = '${apiVerifyUrl}auth/verify';
  static const profileUrl = '${apiVerifyUrl}auth/getProfile';
  static const betValueUrl = '${apiVerifyUrl}auth/getBetValues';
  static const updateProfileUrl = '${apiVerifyUrl}auth/update_profile';
  static const createRoomUrl = '${apiVerifyUrl}game/createRoom';
  static const joinRoomUrl = '${apiVerifyUrl}game/joinRoom';
  static const cancelRoomUrl = '${apiVerifyUrl}game/joinRoom';
  static const getCoinsValueUrl = '${apiVerifyUrl}game/getCoinsValues';
  static const addCoinsUrl = '${apiVerifyUrl}auth/add-coins';
  static const getTransactionUrl = '${apiVerifyUrl}setting/transactions?';
  static const getAllSettingsUrl = '${apiVerifyUrl}setting/getAllSettings';
  static const getBannersUrl = '${apiVerifyUrl}setting/banners';
  static const getTournamentsUrl = '${apiVerifyUrl}game/tournaments?type=2P';
  static const joinMatchmakingUrl = '${apiVerifyUrl}game/matchmaking/join';
  static const cancelMatchmakingUrl = '${apiVerifyUrl}game/matchmaking/cancel';
  static const payoutDetailsUrl = '${apiVerifyUrl}wallet/payout-details';
  static const notificationsUrl = '${apiVerifyUrl}notifications';

  // ── Deposit & Wallet Payment Endpoints ──
  static const applyCouponUrl = '${apiVerifyUrl}wallet/deposit/apply-coupon';
  static const paymentMethodsUrl = '${apiVerifyUrl}wallet/payment-methods';
  static const submitDepositUrl = '${apiVerifyUrl}wallet/deposit';

  // ── History & Withdraw Endpoints ──
  static const gameHistoryUrl = '${apiVerifyUrl}game/history?limit=20&offset=0&status=all';
  static const transactionHistoryUrl = '${apiVerifyUrl}wallet/transaction-history';
  static const withdrawUrl = '${apiVerifyUrl}wallet/withdraw';
  static const changePasswordUrl = '${apiVerifyUrl}auth/change-password';
}
