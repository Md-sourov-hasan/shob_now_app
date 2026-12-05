import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:get/get.dart';
import 'package:shob_now_app/core/common/widgets/storefront_widgets.dart';
import 'package:shob_now_app/core/utils/constants/colors.dart';
import 'package:shob_now_app/core/utils/sizer.dart';
import 'package:shob_now_app/features/authentication/controllers/auth_controller.dart';
import 'package:shob_now_app/features/wishlist/controllers/wishlist_controller.dart';
import 'package:shob_now_app/routes/app_routes.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.email,
    this.challengeId,
    this.verification = false,
    this.returnTo,
  });

  final String? email;
  final String? challengeId;
  final bool verification;
  final String? returnTo;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const Color _loginPink = Color(0xFFE72C7E);
  static const Color _loginInk = Color(0xFF101014);
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();
  bool _isRegister = false;
  bool _showPassword = false;

  @override
  void initState() {
    super.initState();
    _email.text = widget.email ?? '';
    if (widget.challengeId != null)
      Get.find<AuthController>().challengeId.value = widget.challengeId!;
  }

  @override
  void dispose() {
    for (final field in [_name, _email, _phone, _password, _code]) {
      field.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    if (widget.verification) return _buildVerification(context, auth);
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF4F8),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            bottom: -keyboardInset,
            child: Image.asset(
              'assets/images/auth/login-ribbon-background-v2.png',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),
          Positioned.fill(
            bottom: -keyboardInset,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x1AFFF5FA),
                    Color(0x12FCE8F1),
                    Color(0x2BFFF7FA),
                  ],
                  stops: [0, .38, .78],
                ),
              ),
            ),
          ),
          SafeArea(
            child: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverToBoxAdapter(child: _buildTopBar(context)),
                SliverToBoxAdapter(child: _buildWelcome()),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(18.w, 4.h, 18.w, 14.h),
                    child: _buildLoginCard(auth),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 20.h),
                    child: Center(
                      child: Text(
                        'BEAUTY, MADE PERSONAL  ·  SHOBNOW',
                        style: TextStyle(
                          color: _loginInk.withValues(alpha: .56),
                          fontSize: 9.sp,
                          letterSpacing: 1.7,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: SizedBox(height: 130.h)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(18.w, 8.h, 20.w, 4.h),
    child: Row(
      children: [
        Material(
          color: Colors.white.withValues(alpha: .82),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => context.pop(),
            child: SizedBox(
              width: 42.w,
              height: 42.w,
              child: Icon(
                Icons.arrow_back_rounded,
                size: 20.r,
                color: _loginInk,
              ),
            ),
          ),
        ),
        const Spacer(),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .8),
            borderRadius: BorderRadius.circular(30.r),
            border: Border.all(color: Colors.white.withValues(alpha: .85)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_rounded, size: 12.r, color: _loginPink),
              6.horizontalSpace,
              Text(
                'SECURE SIGN IN',
                style: TextStyle(
                  color: _loginInk,
                  fontSize: 8.sp,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildWelcome() => Padding(
    padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 25.h),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Image.asset(
              'assets/images/brand/background-removed-cropped.png',
              width: 94.w,
              height: 40.h,
              fit: BoxFit.contain,
            ),
            9.horizontalSpace,
            Container(
              width: 4.r,
              height: 4.r,
              decoration: const BoxDecoration(
                color: _loginPink,
                shape: BoxShape.circle,
              ),
            ),
            5.horizontalSpace,
            Text(
              'YOUR BEAUTY EDIT',
              style: TextStyle(
                color: _loginInk,
                fontSize: 8.sp,
                letterSpacing: 1.15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        18.verticalSpace,
        Text(
          _isRegister ? 'A little more you.' : 'Your favourites\nmissed you.',
          style: TextStyle(
            color: _loginInk,
            fontSize: 31.sp,
            height: 1.04,
            letterSpacing: -.75,
            fontWeight: FontWeight.w800,
          ),
        ),
        8.verticalSpace,
        Text(
          _isRegister
              ? 'Create your account and find your next favourite.'
              : 'Sign in for your personal beauty edit.',
          style: TextStyle(
            color: _loginInk.withValues(alpha: .66),
            fontSize: 12.sp,
            height: 1.4,
          ),
        ),
      ],
    ),
  );

  Widget _buildLoginCard(AuthController auth) => ClipRRect(
    borderRadius: BorderRadius.circular(28.r),
    child: BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: 26, sigmaY: 26),
      child: Container(
        padding: EdgeInsets.fromLTRB(21.w, 22.h, 21.w, 18.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: .84),
              const Color(0xFFFFF6FA).withValues(alpha: .72),
              const Color(0xFFFFFBFD).withValues(alpha: .8),
            ],
          ),
          borderRadius: BorderRadius.circular(28.r),
          border: Border.all(
            color: Colors.white.withValues(alpha: .94),
            width: 1.6,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x42C71F68),
              blurRadius: 38,
              offset: Offset(0, 20),
            ),
            BoxShadow(
              color: Color(0x70FFFFFF),
              blurRadius: 18,
              offset: Offset(-5, -5),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0, .22, .7, 1],
                      colors: [
                        Colors.white.withValues(alpha: .28),
                        Colors.white.withValues(alpha: .08),
                        Colors.transparent,
                        _loginPink.withValues(alpha: .035),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Row(
                children: [
                  Container(
                    width: 7.r,
                    height: 7.r,
                    decoration: const BoxDecoration(
                      color: _loginPink,
                      shape: BoxShape.circle,
                    ),
                  ),
                  7.horizontalSpace,
                  Text(
                    _isRegister ? 'JOIN THE SHOBNOW EDIT' : 'WELCOME BACK',
                    style: TextStyle(
                      color: _loginPink,
                      fontSize: 9.sp,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              6.verticalSpace,
              Text(
                _isRegister ? 'Create your account' : 'Sign in to continue',
                style: TextStyle(
                  color: _loginInk,
                  fontSize: 20.sp,
                  letterSpacing: -.3,
                  fontWeight: FontWeight.w800,
                ),
              ),
              17.verticalSpace,
              if (_isRegister)
                _field(
                  _name,
                  'Full name',
                  prefix: Icons.person_outline_rounded,
                  validator: _required,
                ),
              _field(
                _email,
                'Email address',
                prefix: Icons.mail_outline_rounded,
                keyboard: TextInputType.emailAddress,
                validator: _validEmail,
              ),
              if (_isRegister)
                _field(
                  _phone,
                  'Phone number',
                  prefix: Icons.phone_outlined,
                  keyboard: TextInputType.phone,
                  validator: _validPhone,
                ),
              _field(
                _password,
                'Password',
                prefix: Icons.lock_outline_rounded,
                obscure: !_showPassword,
                suffix: IconButton(
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                  icon: Icon(
                    _showPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 19.r,
                  ),
                  color: AppColors.muted,
                  tooltip: _showPassword ? 'Hide password' : 'Show password',
                ),
                validator: _isRegister ? _validPassword : _requiredPassword,
              ),
              if (!_isRegister)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _requestPasswordReset,
                    style: TextButton.styleFrom(
                      foregroundColor: _loginPink,
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      minimumSize: Size(0, 32.h),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Forgot password?',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              10.verticalSpace,
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  height: 52.h,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_loginPink, Color(0xFFC71F68)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(15.r),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x40E72C7E),
                          blurRadius: 17,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: FilledButton(
                      onPressed: auth.isLoading.value ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        disabledBackgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15.r),
                        ),
                      ),
                      child: auth.isLoading.value
                          ? SizedBox(
                              width: 19.r,
                              height: 19.r,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _isRegister ? 'Create account' : 'Sign in',
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                9.horizontalSpace,
                                Icon(Icons.arrow_forward_rounded, size: 17.r),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
              13.verticalSpace,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      _isRegister
                          ? 'Already have an account?'
                          : 'New to ShobNow?',
                      style: TextStyle(color: AppColors.muted, fontSize: 11.sp),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _isRegister = !_isRegister),
                    style: TextButton.styleFrom(
                      foregroundColor: _loginPink,
                      padding: EdgeInsets.only(left: 6.w),
                      minimumSize: Size(0, 36.h),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      _isRegister ? 'Sign in' : 'Create account',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildVerification(
    BuildContext context,
    AuthController auth,
  ) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const StorefrontHeader(showBack: true, title: 'Verify email'),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(22.r),
              child: SingleChildScrollView(
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56.w,
                    height: 56.w,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(18.r),
                    ),
                    child: Icon(
                      Icons.mark_email_read_outlined,
                      color: AppColors.primary,
                      size: 28.r,
                    ),
                  ),
                  18.verticalSpace,
                  Text(
                    'Check your inbox',
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: 23.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  7.verticalSpace,
                  Text(
                    'Enter the 6-digit code sent to ${widget.email ?? auth.pendingEmail.value}.',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 12.sp,
                      height: 1.45,
                    ),
                  ),
                  22.verticalSpace,
                  TextField(
                    controller: _code,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    maxLength: 6,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: 23.sp,
                      letterSpacing: 9,
                      fontWeight: FontWeight.w800,
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: '••••••',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15.r),
                        borderSide: const BorderSide(
                          color: AppColors.primaryBorder,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15.r),
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 1.4,
                        ),
                      ),
                    ),
                  ),
                  16.verticalSpace,
                  Obx(
                    () => SizedBox(
                      height: 49.h,
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: auth.isLoading.value
                            ? null
                            : () => _verify(context, auth),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                        ),
                        child: auth.isLoading.value
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text('Verify code'),
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      'The code is valid for a limited time.',
                      style: TextStyle(color: AppColors.muted, fontSize: 10.sp),
                    ),
                  ),
                  Center(
                    child: TextButton(
                      onPressed: auth.isLoading.value ? null : _resendCode,
                      child: const Text('Resend verification code'),
                    ),
                  ),
                  SizedBox(height: 130.h),
                ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = Get.find<AuthController>();
    String? error;
    if (_isRegister) {
      error = await auth.register(
        name: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        password: _password.text,
      );
    } else {
      error = await auth.login(
        email: _email.text.trim(),
        password: _password.text,
      );
    }
    if (!mounted) return;
    if (error != null) {
      return;
    }
    if (auth.otpType.value == 'ACCOUNT_VERIFY' ||
        auth.otpType.value == 'LOGIN') {
      context.push(
        '/verify-login?email=${Uri.encodeComponent(auth.pendingEmail.value)}&challengeId=${Uri.encodeComponent(auth.challengeId.value)}&returnTo=${Uri.encodeComponent(widget.returnTo ?? '')}',
      );
    }
  }

  Future<void> _verify(BuildContext context, AuthController auth) async {
    if (_code.text.trim().length != 6) {
      Get.snackbar(
        'Enter your code',
        'The code should have 6 digits.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    final type = auth.otpType.value;
    if (type != 'PASSWORD_RESET' || !auth.hasVerifiedPasswordResetCode) {
      final error = await auth.verifyCode(_code.text.trim());
      if (!mounted) return;
      if (error != null) return;
    }
    if (type == 'ACCOUNT_VERIFY') {
      Get.snackbar(
        'Email verified',
        'Your account is ready. Sign in to continue.',
        snackPosition: SnackPosition.BOTTOM,
      );
      context.go(AppRoute.signInScreen);
    } else if (auth.isSignedIn) {
      Get.find<WishlistController>().savePendingFavorite();
      context.go(widget.returnTo?.isNotEmpty == true ? widget.returnTo! : AppRoute.homeScreen);
    } else if (type == 'PASSWORD_RESET') {
      final newPassword = await _promptNewPassword(context);
      if (newPassword == null || !mounted) return;
      final resetError = await auth.resetPassword(newPassword);
      if (!mounted) return;
      if (resetError != null) return;
      Get.snackbar('Password updated', 'Sign in with your new password.', snackPosition: SnackPosition.BOTTOM);
      context.go(AppRoute.signInScreen);
    } else {
      Get.snackbar(
        'Email verified',
        'Your account is ready. Sign in to continue.',
        snackPosition: SnackPosition.BOTTOM,
      );
      context.go(AppRoute.signInScreen);
    }
  }

  Future<void> _resendCode() async {
    final auth = Get.find<AuthController>();
    final error = await auth.resendCode();
    if (!mounted) return;
    if (error != null) return;
    Get.snackbar(
      'Code sent',
      'Check your email for a new verification code.',
      snackPosition: SnackPosition.BOTTOM,
      margin: EdgeInsets.all(14.r),
    );
  }

  Future<void> _requestPasswordReset() async {
    final email = _email.text.trim();
    if (_validEmail(email) != null) {
      Get.snackbar(
        'Enter your email',
        'Add a valid email address before requesting a password reset.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    final auth = Get.find<AuthController>();
    final error = await auth.requestPasswordReset(email);
    if (!mounted) return;
    if (error != null) return;
    _code.clear();
    context.push(
      '/verify-login?email=${Uri.encodeComponent(auth.pendingEmail.value)}',
    );
  }

  Future<String?> _promptNewPassword(BuildContext context) async {
    final controller = TextEditingController();
    final password = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Choose a new password'),
        content: TextField(
          controller: controller,
          obscureText: true,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'New password'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final value = controller.text;
              final error = _passwordError(value);
              if (error != null) {
                Get.snackbar('Password is too weak', error);
                return;
              }
              Navigator.pop(dialogContext, value);
            },
            child: const Text('Update password'),
          ),
        ],
      ),
    );
    controller.dispose();
    return password;
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    required IconData prefix,
    TextInputType? keyboard,
    bool obscure = false,
    Widget? suffix,
    String? Function(String?)? validator,
  }) => Padding(
    padding: EdgeInsets.only(bottom: 11.h),
    child: TextFormField(
      controller: controller,
      keyboardType: keyboard,
      obscureText: obscure,
      validator: validator,
      style: TextStyle(
        fontSize: 12.sp,
        color: _loginInk,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        prefixIcon: Icon(prefix, color: _loginPink, size: 19.r),
        suffixIcon: suffix,
        labelText: label,
        labelStyle: TextStyle(color: AppColors.muted, fontSize: 11.sp),
        floatingLabelStyle: TextStyle(
          color: _loginPink,
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
        ),
        filled: true,
        fillColor: const Color(0xFFFFF8FB),
        contentPadding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 15.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: BorderSide(color: _loginPink.withValues(alpha: .12)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: BorderSide(color: _loginPink.withValues(alpha: .12)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: const BorderSide(color: _loginPink, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: const BorderSide(color: AppColors.error, width: 1.4),
        ),
      ),
    ),
  );
  String? _required(String? value) =>
      value == null || value.trim().length < 2 ? 'Enter your name' : null;
  String? _validEmail(String? value) =>
      value == null ||
          !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim())
      ? 'Enter a valid email'
      : null;
  String? _validPassword(String? value) => _passwordError(value);

  String? _requiredPassword(String? value) =>
      value == null || value.isEmpty ? 'Enter your password' : null;

  String? _passwordError(String? value) {
    if (value == null || value.length < 8) return 'Use at least 8 characters';
    if (!RegExp(r'[a-z]').hasMatch(value)) return 'Add a lowercase letter';
    if (!RegExp(r'[A-Z]').hasMatch(value)) return 'Add an uppercase letter';
    if (!RegExp(r'\d').hasMatch(value)) return 'Add a number';
    if (!RegExp(r'[^A-Za-z0-9\s]').hasMatch(value)) return 'Add a symbol';
    if (value.length > 72) return 'Use 72 characters or fewer';
    return null;
  }

  String? _validPhone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return RegExp(r'^(?:01[3-9]\d{8}|\+?8801[3-9]\d{8})$').hasMatch(value.trim())
        ? null
        : 'Enter a valid Bangladesh mobile number';
  }
}
