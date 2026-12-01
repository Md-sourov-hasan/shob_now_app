import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:get/get.dart';
import 'package:shob_now_app/core/common/widgets/storefront_widgets.dart';
import 'package:shob_now_app/core/utils/constants/colors.dart';
import 'package:shob_now_app/core/utils/sizer.dart';
import 'package:shob_now_app/features/authentication/controllers/auth_controller.dart';
import 'package:shob_now_app/routes/app_routes.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.email, this.challengeId, this.verification = false});

  final String? email;
  final String? challengeId;
  final bool verification;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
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
    if (widget.challengeId != null) Get.find<AuthController>().challengeId.value = widget.challengeId!;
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
    return Scaffold(body: SafeArea(child: CustomScrollView(slivers: [
      const SliverToBoxAdapter(child: StorefrontHeader(showBack: true, title: '')),
      SliverToBoxAdapter(child: Padding(padding: EdgeInsets.fromLTRB(23.w, 18.h, 23.w, 26.h), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 58.w, height: 58.w, decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(18.r)), child: Icon(Icons.shopping_bag_outlined, color: AppColors.primary, size: 29.r)),
        17.verticalSpace,
        Text(_isRegister ? 'Create your account' : 'Good to see you again', style: TextStyle(color: AppColors.ink, fontSize: 24.sp, height: 1.15, fontWeight: FontWeight.w800)),
        7.verticalSpace,
        Text(_isRegister ? 'Join ShobNow for a more personal shopping experience.' : 'Sign in to track orders and save your favourites.', style: TextStyle(color: AppColors.muted, fontSize: 12.sp, height: 1.4)),
      ]))),
      SliverToBoxAdapter(child: Padding(padding: EdgeInsets.symmetric(horizontal: 20.w), child: Form(key: _formKey, child: Column(children: [
        if (_isRegister) _field(_name, 'Full name', prefix: Icons.person_outline_rounded, validator: _required),
        _field(_email, 'Email address', prefix: Icons.mail_outline_rounded, keyboard: TextInputType.emailAddress, validator: _validEmail),
        if (_isRegister) _field(_phone, 'Phone number', prefix: Icons.phone_outlined, keyboard: TextInputType.phone),
        _field(_password, 'Password', prefix: Icons.lock_outline_rounded, obscure: !_showPassword, suffix: IconButton(onPressed: () => setState(() => _showPassword = !_showPassword), icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 19.r)), validator: _validPassword),
        if (!_isRegister) Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => Get.snackbar('Reset password', 'Password reset is handled by email verification.', snackPosition: SnackPosition.BOTTOM), child: const Text('Forgot password?'))),
        10.verticalSpace,
        Obx(() => SizedBox(width: double.infinity, height: 50.h, child: FilledButton(onPressed: auth.isLoading.value ? null : _submit, style: FilledButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r))), child: auth.isLoading.value ? const SizedBox(width: 19, height: 19, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(_isRegister ? 'Create account' : 'Sign in', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800))))),
        14.verticalSpace,
        Row(children: [const Expanded(child: Divider(color: AppColors.divider)), Padding(padding: EdgeInsets.symmetric(horizontal: 10.w), child: Text('OR', style: TextStyle(color: AppColors.muted, fontSize: 10.sp, fontWeight: FontWeight.w600))), const Expanded(child: Divider(color: AppColors.divider))]),
        12.verticalSpace,
        OutlinedButton.icon(onPressed: () => setState(() => _isRegister = !_isRegister), style: OutlinedButton.styleFrom(minimumSize: Size(double.infinity, 46.h), foregroundColor: AppColors.ink, side: const BorderSide(color: AppColors.primaryBorder), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13.r))), icon: Icon(_isRegister ? Icons.login_rounded : Icons.person_add_alt_rounded), label: Text(_isRegister ? 'I already have an account' : 'Create a new account')),
      ])))),
      SliverToBoxAdapter(child: SizedBox(height: 28.h)),
    ])));
  }

  Widget _buildVerification(BuildContext context, AuthController auth) => Scaffold(body: SafeArea(child: Column(children: [
    const StorefrontHeader(showBack: true, title: 'Verify email'),
    Expanded(child: Padding(padding: EdgeInsets.all(22.r), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 56.w, height: 56.w, decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(18.r)), child: Icon(Icons.mark_email_read_outlined, color: AppColors.primary, size: 28.r)),
      18.verticalSpace,
      Text('Check your inbox', style: TextStyle(color: AppColors.ink, fontSize: 23.sp, fontWeight: FontWeight.w800)),
      7.verticalSpace,
      Text('Enter the 6-digit code sent to ${widget.email ?? auth.pendingEmail.value}.', style: TextStyle(color: AppColors.muted, fontSize: 12.sp, height: 1.45)),
      22.verticalSpace,
      TextField(controller: _code, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)], maxLength: 6, textAlign: TextAlign.center, style: TextStyle(color: AppColors.ink, fontSize: 23.sp, letterSpacing: 9, fontWeight: FontWeight.w800), decoration: InputDecoration(counterText: '', hintText: '••••••', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(15.r), borderSide: const BorderSide(color: AppColors.primaryBorder)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15.r), borderSide: const BorderSide(color: AppColors.primary, width: 1.4)))),
      16.verticalSpace,
      Obx(() => SizedBox(height: 49.h, width: double.infinity, child: FilledButton(onPressed: auth.isLoading.value ? null : () => _verify(context, auth), style: FilledButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r))), child: auth.isLoading.value ? const CircularProgressIndicator(color: Colors.white) : const Text('Verify code')))),
      const Spacer(),
      Center(child: Text('The code is valid for a limited time.', style: TextStyle(color: AppColors.muted, fontSize: 10.sp))),
    ]))),
  ])));

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = Get.find<AuthController>();
    String? error;
    if (_isRegister) {
      error = await auth.register(name: _name.text.trim(), email: _email.text.trim(), phone: _phone.text.trim(), password: _password.text);
    } else {
      error = await auth.login(email: _email.text.trim(), password: _password.text);
    }
    if (!mounted) return;
    if (error != null) {
      Get.snackbar(_isRegister ? 'Could not create account' : 'Could not sign in', error, snackPosition: SnackPosition.BOTTOM, margin: EdgeInsets.all(14.r), duration: const Duration(seconds: 4));
      return;
    }
    if (auth.otpType.value == 'ACCOUNT_VERIFY' || auth.otpType.value == 'LOGIN') {
      context.push('/verify-login?email=${Uri.encodeComponent(auth.pendingEmail.value)}&challengeId=${Uri.encodeComponent(auth.challengeId.value)}');
    }
  }

  Future<void> _verify(BuildContext context, AuthController auth) async {
    if (_code.text.trim().length != 6) {
      Get.snackbar('Enter your code', 'The code should have 6 digits.', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    final type = auth.otpType.value;
    final error = await auth.verifyCode(_code.text.trim());
    if (!mounted) return;
    if (error != null) {
      Get.snackbar('Could not verify code', error, snackPosition: SnackPosition.BOTTOM, margin: EdgeInsets.all(14.r));
      return;
    }
    if (type == 'LOGIN' && auth.isSignedIn) {
      context.go(AppRoute.accountScreen);
    } else {
      Get.snackbar('Email verified', 'Your account is ready. Sign in to continue.', snackPosition: SnackPosition.BOTTOM);
      context.go(AppRoute.loginScreen);
    }
  }

  Widget _field(TextEditingController controller, String label, {required IconData prefix, TextInputType? keyboard, bool obscure = false, Widget? suffix, String? Function(String?)? validator}) => Padding(padding: EdgeInsets.only(bottom: 12.h), child: TextFormField(controller: controller, keyboardType: keyboard, obscureText: obscure, validator: validator, style: TextStyle(fontSize: 12.sp, color: AppColors.text), decoration: InputDecoration(prefixIcon: Icon(prefix, color: AppColors.muted, size: 19.r), suffixIcon: suffix, labelText: label, labelStyle: TextStyle(color: AppColors.muted, fontSize: 11.sp), filled: true, fillColor: Colors.white, contentPadding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 15.h), border: OutlineInputBorder(borderRadius: BorderRadius.circular(13.r), borderSide: const BorderSide(color: AppColors.divider)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13.r), borderSide: const BorderSide(color: AppColors.divider)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13.r), borderSide: const BorderSide(color: AppColors.primary)))));

  String? _required(String? value) => value == null || value.trim().length < 2 ? 'Enter your name' : null;
  String? _validEmail(String? value) => value == null || !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim()) ? 'Enter a valid email' : null;
  String? _validPassword(String? value) => value == null || value.length < 8 ? 'Use at least 8 characters' : null;
}
