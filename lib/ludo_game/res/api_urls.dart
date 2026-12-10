class ApiUrls {
  static const baseUrl = 'https://nexludo.consultify.site/';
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
}
