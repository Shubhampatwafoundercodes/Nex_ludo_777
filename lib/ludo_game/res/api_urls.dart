class ApiUrls {
  static const baseUrl = 'https://root.oxymillion.online/';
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
  static const getTransactionUrl = '${apiVerifyUrl}setting/transactions?';

}
