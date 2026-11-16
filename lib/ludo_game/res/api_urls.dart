class ApiUrls {
  static const baseUrl = 'https://ludoforalladmin.wingo4all.site/';
  static const apiVerifyUrl = '${baseUrl}api/';
  static const loginUrl = '${apiVerifyUrl}auth/login';
  static const verifyUrl = '${apiVerifyUrl}auth/verify';
  static const profileUrl = '${apiVerifyUrl}auth/getProfile';
  static const betValueUrl = '${apiVerifyUrl}auth/getBetValues';
  static const updateProfileUrl = '${apiVerifyUrl}auth/selectAvatar';
  static const createRoomUrl = '${apiVerifyUrl}game/createRoom';
  static const joinRoomUrl = '${apiVerifyUrl}game/joinRoom';
  static const cancelRoomUrl = '${apiVerifyUrl}game/joinRoom';
  static const getCoinsValueUrl = '${apiVerifyUrl}game/getCoinsValues';
  static const addCoinsUrl = '${apiVerifyUrl}auth/add-coins';
  static const getTransactionUrl = '${apiVerifyUrl}setting/transactions?';
  static const getAllSettingsUrl = '${apiVerifyUrl}setting/getAllSettings';

}
