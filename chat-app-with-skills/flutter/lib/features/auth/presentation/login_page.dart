import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'login_controller.dart';
import 'otp_login_controller.dart';
import '../../../core/providers.dart';
import '../../../core/utils/api_error.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _accountCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  bool _useOtp = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _accountCtrl.text = 'chenergoudoge@icloud.com';
    _passwordCtrl.text = '123456';
  }

  @override
  void dispose() {
    _accountCtrl.dispose();
    _passwordCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final state = ref.watch(loginControllerProvider);
    final otpState = ref.watch(otpLoginControllerProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final primaryColor = colorScheme.primary;
    final primaryContainer = colorScheme.primaryContainer;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 48,
                          color: primaryColor,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          strings.t('login'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Welcome back',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 32),
                        Container(
                          decoration: BoxDecoration(
                            color: primaryContainer,
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: TextField(
                            controller: _accountCtrl,
                            decoration: InputDecoration(
                              hintText: strings.t('phone_or_email'),
                              prefixIcon: Icon(Icons.person_outline, color: primaryColor),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              hintStyle: TextStyle(color: Colors.grey[500]),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (!_useOtp)
                          Container(
                            decoration: BoxDecoration(
                              color: primaryContainer,
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: TextField(
                              controller: _passwordCtrl,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                hintText: strings.t('password'),
                                prefixIcon: Icon(Icons.lock_outline, color: primaryColor),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                    color: Colors.grey[500],
                                  ),
                                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                hintStyle: TextStyle(color: Colors.grey[500]),
                              ),
                            ),
                          ),
                        if (_useOtp)
                          Container(
                            decoration: BoxDecoration(
                              color: primaryContainer,
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: TextField(
                              controller: _otpCtrl,
                              decoration: InputDecoration(
                                hintText: strings.t('otp_code'),
                                prefixIcon: Icon(Icons.sms_outlined, color: primaryColor),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                hintStyle: TextStyle(color: Colors.grey[500]),
                              ),
                            ),
                          ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: (_useOtp ? otpState.loading : state.loading)
                                ? null
                                : () async {
                                    final deviceStorage = ref.read(deviceStorageProvider);
                                    final deviceId = await deviceStorage.getOrCreateDeviceId();
                                    final platform = deviceStorage.platform();
                                    bool ok = false;
                                    if (_useOtp) {
                                      ok = await ref.read(otpLoginControllerProvider.notifier).verifyOtp(
                                            _accountCtrl.text.trim(),
                                            _otpCtrl.text.trim(),
                                            deviceId,
                                            platform,
                                          );
                                    } else {
                                      ok = await ref.read(loginControllerProvider.notifier).login(
                                            _accountCtrl.text.trim(),
                                            _passwordCtrl.text,
                                            deviceId,
                                            platform,
                                          );
                                    }
                                    if (ok && mounted) context.go('/conversations');
                                  },
                            child: (_useOtp ? otpState.loading : state.loading)
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                                  )
                                : Text(
                                    _useOtp ? strings.t('verify') : strings.t('login'),
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton.icon(
                              onPressed: () => setState(() => _useOtp = !_useOtp),
                              icon: Icon(
                                _useOtp ? Icons.lock_outlined : Icons.sms_outlined,
                                size: 18,
                              ),
                              label: Text(
                                _useOtp ? strings.t('use_password') : strings.t('use_otp'),
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => _showRegister(context),
                              icon: const Icon(Icons.person_add_outlined, size: 18),
                              label: Text(
                                strings.t('register'),
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                        if (_useOtp)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: TextButton.icon(
                              onPressed: otpState.loading
                                  ? null
                                  : () async {
                                      final account = _accountCtrl.text.trim();
                                      if (account.isEmpty) return;
                                      final type = account.contains('@') ? 'email' : 'phone';
                                      await ref.read(otpLoginControllerProvider.notifier).sendOtp(account, type);
                                    },
                              icon: const Icon(Icons.send_outlined, size: 18),
                              label: Text(
                                strings.t('send_otp'),
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ),
                        if (state.error != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(2),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.error_outline, size: 18, color: Colors.red.shade700),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    state.error!,
                                    style: TextStyle(fontSize: 13, color: Colors.red.shade700),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (otpState.error != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(2),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.error_outline, size: 18, color: Colors.red.shade700),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    otpState.error!,
                                    style: TextStyle(fontSize: 13, color: Colors.red.shade700),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showRegister(BuildContext context) async {
    final strings = ref.read(stringsProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final primaryColor = colorScheme.primary;
    final primaryContainer = colorScheme.primaryContainer;
    final accountCtrl = TextEditingController();
    final pwdCtrl = TextEditingController();
    final otpCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      strings.t('register'),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      decoration: BoxDecoration(
                        color: primaryContainer,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: TextField(
                        controller: accountCtrl,
                        decoration: InputDecoration(
                          hintText: strings.t('phone_or_email'),
                          prefixIcon: Icon(Icons.person_outline, color: primaryColor),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          hintStyle: TextStyle(color: Colors.grey[500]),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: primaryContainer,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: TextField(
                        controller: pwdCtrl,
                        decoration: InputDecoration(
                          hintText: strings.t('password'),
                          prefixIcon: Icon(Icons.lock_outline, color: primaryColor),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          hintStyle: TextStyle(color: Colors.grey[500]),
                        ),
                        obscureText: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: primaryContainer,
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: TextField(
                              controller: otpCtrl,
                              decoration: InputDecoration(
                                hintText: strings.t('otp_code'),
                                prefixIcon: Icon(Icons.sms_outlined, color: primaryColor),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                hintStyle: TextStyle(color: Colors.grey[500]),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: () async {
                            final account = accountCtrl.text.trim();
                            if (account.isEmpty) return;
                            final type = account.contains('@') ? 'email' : 'phone';
                            await ref.read(authApiProvider).sendOtp(account, type);
                          },
                          icon: const Icon(Icons.send_outlined, size: 16),
                          label: Text(strings.t('send_otp')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: Text(strings.t('cancel')),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: Text(strings.t('register')),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
    if (ok == true) {
      final deviceStorage = ref.read(deviceStorageProvider);
      final deviceId = await deviceStorage.getOrCreateDeviceId();
      final platform = deviceStorage.platform();
      try {
        final data = await ref.read(authApiProvider).register(
              accountCtrl.text.trim(),
              pwdCtrl.text.trim(),
              otpCtrl.text.trim(),
              deviceId,
              platform,
            );
        final access = (data['access_token'] ?? data['accessToken']) as String;
        final refresh = (data['refresh_token'] ?? data['refreshToken']) as String;
        await ref.read(tokenStorageProvider).saveTokens(access, refresh);
        ref.read(wsServiceProvider).connect();
        if (context.mounted) {
          context.go('/conversations');
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(parseApiError(e, strings: strings))));
        }
      }
    }
  }
}
