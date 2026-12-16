import 'dart:math';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:strung/features/authentication/presentation/cubit/login_cubit.dart';
import 'package:strung/gen/assets.gen.dart';
import 'package:strung/global/routes/app_router.dart';
import 'package:strung/global/theme/colors.dart';
import 'package:strung/global/util/extensions/context_extension.dart';
import 'package:strung/global/util/extensions/text_style_extension.dart';
import 'package:strung/global/widgets/app_button.dart';
import 'package:strung/global/widgets/app_text_field.dart';
import 'package:strung/global/widgets/loading/loading_overlay_extension.dart';
import 'package:strung/global/widgets/space.dart';
import 'package:strung/global/widgets/toast.dart';

@RoutePage()
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Errors only start updating while typing after a failed attempt.
  var _autovalidateMode = AutovalidateMode.disabled;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your email address';
    if (!_emailPattern.hasMatch(email)) return 'Enter a valid email address';
    return null;
  }

  String? _validatePassword(String? value) =>
      (value ?? '').isEmpty ? 'Enter your password' : null;

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      return;
    }
    FocusScope.of(context).unfocus();
    // Navigate to the home screen till real endpoints are added
    context.router.replaceAll([const HomeRoute()]);

    // context.read<LoginCubit>().login(
    //   email: _emailController.text.trim(),
    //   password: _passwordController.text,
    // );
  }

  void _onStateChanged(BuildContext context, LoginState state) {
    switch (state) {
      case LoginInitial():
        break;
      case LoginLoading():
        context.showLoader();
      case LoginSuccess():
        context.hideLoader();
        context.router.replaceAll([const HomeRoute()]);
      case LoginError(:final title, :final message):
        context.hideLoader();
        showAppToast(
          context,
          type: ToastType.error,
          title: title ?? 'Login failed',
          description: message,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginCubit, LoginState>(
      listener: _onStateChanged,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: AppColors.white,
          body: Stack(
            children: [
              // Sized by width alone so the waves keep their proportions.
              Positioned(
                left: context.eqW(-165.0),
                top: context.eqW(-371.0),
                width: context.eqW(776.45),
                child: Assets.images.waveBackground.svg(
                  excludeFromSemantics: true,
                ),
              ),
              SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    _buildHeader(context),
                    Expanded(
                      child: CustomScrollView(
                        slivers: [
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: _buildContent(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.eqW(16.0),
        vertical: context.eqH(6.0),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: IconButton(
          tooltip: 'Back',
          onPressed: () => context.router.maybePop(),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.white,
            fixedSize: Size.square(context.eqR(40.0)),
            minimumSize: Size.zero,
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          // The exported arrow points up.
          icon: RotatedBox(
            quarterTurns: 3,
            child: Assets.images.arrowBack.svg(excludeFromSemantics: true),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final bodyStyle = context.textTheme.bodyMedium;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.eqW(16.0),
        context.eqH(20.0),
        context.eqW(16.0),
        max(context.eqH(37.0), context.bottomPadding),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Welcome back',
            style: context.textTheme.headlineLarge
                ?.copyWith(letterSpacing: -0.8)
                .w800
                .lh(38.0 / 32.0)
                .c(AppColors.textPrimary),
          ),
          VerticalSpacing(context.eqH(8.0)),
          Text(
            'Log in to your Strung account to manage your money, payments, '
            'and more.',
            style: bodyStyle.c(AppColors.textTertiary),
          ),
          VerticalSpacing(context.eqH(32.0)),
          _buildForm(context),
          VerticalSpacing(context.eqH(16.0)),
          Align(
            alignment: Alignment.centerRight,
            child: _buildLink(context, 'Forgot Password'),
          ),
          VerticalSpacing(context.eqH(32.0)),
          AppButton.primary(text: 'Log In', onTap: _submit),
          VerticalSpacing(context.eqH(24.0)),
          const Spacer(),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: context.eqW(4.0),
            children: [
              Text(
                'New to Strung?',
                style: bodyStyle.c(AppColors.textTertiary),
              ),
              _buildLink(context, 'Create an account'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    return Form(
      key: _formKey,
      autovalidateMode: _autovalidateMode,
      child: AutofillGroup(
        child: Column(
          spacing: context.eqH(20.0),
          children: [
            AppTextField(
              label: 'Email address',
              placeholder: 'Enter your email address',
              icon: Assets.images.mail,
              controller: _emailController,
              validator: _validateEmail,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
            ),
            AppTextField(
              label: 'Password',
              placeholder: 'Enter your password',
              icon: Assets.images.lock,
              controller: _passwordController,
              validator: _validatePassword,
              obscureText: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onSubmitted: _submit,
            ),
          ],
        ),
      ),
    );
  }

  /// Shown as designed, but these don't lead anywhere yet.
  Widget _buildLink(BuildContext context, String text) {
    return TextButton(
      onPressed: () {},
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        minimumSize: Size.zero,
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: context.textTheme.bodyMedium.w500,
      ),
      child: Text(text),
    );
  }
}
