import 'package:dio/dio.dart';
import '../localization/app_localizations.dart';

const Map<String, String> _errorCodeKey = {
  'COMMON_001': 'error_bad_request',
  'COMMON_002': 'error_unauthorized',
  'COMMON_003': 'error_forbidden',
  'COMMON_004': 'error_not_found',
  'COMMON_500': 'error_internal',
  'AUTH_001': 'error_auth_invalid_credentials',
  'AUTH_002': 'error_auth_otp_expired',
  'AUTH_003': 'error_auth_otp_invalid',
  'AUTH_004': 'error_auth_device_revoked',
  'AUTH_005': 'error_auth_rate_limited',
  'MSG_001': 'error_msg_conversation_not_found',
  'MSG_002': 'error_msg_recall_expired',
  'MSG_003': 'error_msg_not_member',
};

String parseApiError(Object error, {AppStrings? strings}) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map) {
      final code = data['code']?.toString();
      if (strings != null && code != null) {
        final key = _errorCodeKey[code];
        if (key != null) return strings.t(key);
      }
      final msg = data['message']?.toString();
      if (msg != null && msg.isNotEmpty) return msg;
    }
    final status = error.response?.statusCode;
    if (strings != null) {
      return status == null ? strings.t('error_network') : strings.f('error_http', {'code': '$status'});
    }
    return status == null ? 'Network error' : 'HTTP $status';
  }
  if (strings != null) return strings.t('error_unknown');
  return error.toString();
}
