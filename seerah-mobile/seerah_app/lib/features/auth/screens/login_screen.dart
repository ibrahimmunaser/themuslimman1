import 'dart:async';
import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/iap_provider.dart';
import '../../../core/providers/part_provider.dart';
import '../../../core/providers/progress_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/adaptive_icons.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../l10n/app_strings.dart';
import '../widgets/auth_field.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final String? prefillEmail;
  const LoginScreen({super.key, this.prefillEmail});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailCtrl;
  final _passCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(text: widget.prefillEmail ?? '');
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _openForgotPassword(BuildContext context) {
    final typed = _emailCtrl.text.trim();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _ForgotPasswordScreen(
          initialEmail: typed.contains('@') ? typed : '',
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // Guest who already purchased must upgrade in-place (same user id) —
    // signing into a *different* email orphans the Play/App Store purchase
    // on the abandoned guest forever (cleanup skips purchase-holders).
    final prior = ref.read(authProvider);
    if (prior.isAnonymous && prior.hasAccess) {
      if (!mounted) return;
      final lang = ref.read(courseLangProvider);
      final choice = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(t(lang, 'purchaseOnThisDevice')),
          content: Text(t(lang, 'guestHasAccessWarning')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'cancel'),
              child: Text(t(lang, 'cancel')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'signup'),
              child: Text(t(lang, 'createAccount')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'signin'),
              child: Text(t(lang, 'signIn')),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (choice == 'signup') {
        context.go('/signup');
        return;
      }
      if (choice != 'signin') return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    final err = await ref
        .read(authProvider.notifier)
        .login(_emailCtrl.text, _passCtrl.text);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _error = err;
        _loading = false;
      });
      return;
    }
    // Signed in — but deliberately do NOT push this device's cached local
    // progress to the server here. Unlike upgradeAccount() (same user id,
    // safe to push), login() can switch to a COMPLETELY DIFFERENT account
    // than whoever/whatever was last using this device (e.g. a family
    // member signing into their own account on a shared iPad after a guest
    // browsed a few parts). Blindly pushing here would permanently merge
    // that unrelated activity into this account's real progress. Instead,
    // invalidate progressProvider so it rebuilds fresh against the
    // newly-authenticated account — ProgressNotifier._syncFromServer already
    // discards any local cache that doesn't match the server's active
    // profile rather than unioning it in.
    ref.invalidate(progressProvider);
    // Reconciling a store purchase made on this device/install is still
    // safe regardless of whose progress was cached locally — it's tied to
    // the receipt/transaction, not the local progress cache.
    unawaited(ref.read(iapProvider.notifier).restorePurchases());

    // Explicitly navigate rather than relying solely on app_router's
    // redirect to notice the auth-state change: this screen is reached via
    // context.push('/login') (see welcome/landing screens), and a
    // refreshListenable-triggered redirect doesn't reliably unwind that
    // imperatively-pushed page. Without this, the sign-in appeared to do
    // nothing — the user had to trigger some OTHER navigation (back, or a
    // tab tap) before the already-successful login was reflected. Mirrors
    // signup_screen.dart's identical context.go('/dashboard') after a
    // successful upgradeAccount().
    if (!mounted) return;
    context.go('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    return Scaffold(
      body: AppGradientBackground(
        child: SafeArea(
          // This screen now lives inside the bottom-nav shell (AppShell),
          // which already reserves the home-indicator/nav-bar inset for its
          // own bottomNavigationBar and strips that padding back out of the
          // body's MediaQuery — adding bottomSystemInset() here on top of
          // that would double the gap. Plain SafeArea defaults handle it.
          child: LayoutBuilder(
            builder: (context, constraints) {
              // One tree for both the resting page and the open keyboard.
              // Swapping a Spacer for a scroll view (or dropping the Spacer
              // when the keyboard inset arrives) rebuilt the email and
              // password fields, which dropped focus and closed the keyboard
              // on the same tap that opened it.
              final available = constraints.maxHeight;
              final minHeight = !available.isFinite || available < 12
                  ? 0.0
                  : available - 12;
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: minHeight),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // This screen has no AppBar (full-bleed gradient
                            // background), so without an explicit back affordance a
                            // user who opened this from Welcome/Landing had no way
                            // back except the OS swipe-back gesture.
                            Row(
                              children: [
                                IconButton(
                                  icon: const BackIcon(size: 20),
                                  tooltip: t(lang, 'back'),
                                  onPressed: () {
                                    final from = GoRouterState.of(
                                      context,
                                    ).uri.queryParameters['from'];
                                    if (from != null &&
                                        from.startsWith('/') &&
                                        !from.startsWith('//')) {
                                      context.go(from);
                                    } else if (context.canPop()) {
                                      context.pop();
                                    } else {
                                      context.go('/landing');
                                    }
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Column(
                                  children: [
                                    const AppLogo(size: 48),
                                    const SizedBox(height: 16),
                                    Text(
                                      t(lang, 'signInToSeerah'),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.displayMedium,
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      t(lang, 'signInLinkPurchase'),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyMedium,
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                )
                                .animate()
                                .fadeIn(duration: 400.ms)
                                .slideY(begin: -0.2, end: 0),
                            const SizedBox(height: 16),
                            AuthField(
                              label: t(lang, 'email'),
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              validator: (v) => (v == null || !v.contains('@'))
                                  ? t(lang, 'enterValidEmail')
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            AuthField(
                              label: t(lang, 'password'),
                              controller: _passCtrl,
                              obscure: true,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _submit(),
                              validator: (v) => (v == null || v.length < 8)
                                  ? t(lang, 'passwordMinChars')
                                  : null,
                            ),

                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => _openForgotPassword(context),
                                child: Text(t(lang, 'forgotPassword')),
                              ),
                            ),

                            if (_error != null) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.error.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppColors.error.withValues(
                                      alpha: 0.3,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  _error!,
                                  style: const TextStyle(
                                    color: AppColors.error,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ElevatedButton(
                              onPressed: _loading ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.gold,
                                foregroundColor: AppColors.onGold,
                                minimumSize: const Size.fromHeight(52),
                              ),
                              child: _loading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator.adaptive(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.black,
                                            ),
                                      ),
                                    )
                                  : Text(t(lang, 'signIn')),
                            ),

                            const SizedBox(height: 12),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.gold,
                                side: BorderSide(
                                  color: AppColors.gold,
                                  width: 1.4,
                                ),
                                minimumSize: const Size.fromHeight(52),
                              ),
                              onPressed: () => context.go('/signup'),
                              child: Text(t(lang, 'createAccount')),
                            ),

                            const SizedBox(height: 4),
                            // Apple Guideline 5.1.1(v): do not funnel new users into
                            // registration before purchase. Sign-up is optional and later.
                            // push, not go — consistent with every other "View Plans" /
                            // paywall entry point in the app; .go() here wiped the entire
                            // back stack, so bouncing between Login and Landing a few
                            // times left no way back to wherever the user started.
                            TextButton(
                              onPressed: () => context.go('/pricing'),
                              child: Text(
                                t(lang, 'viewPlansNoAccount'),
                                textAlign: TextAlign.center,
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
        ),
      ),
    );
  }
}

class _ForgotPasswordScreen extends ConsumerStatefulWidget {
  final String initialEmail;
  const _ForgotPasswordScreen({this.initialEmail = ''});

  @override
  ConsumerState<_ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<_ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailCtrl;
  bool _loading = false;
  bool _sent = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final lang = ref.read(courseLangProvider);
    try {
      await ApiClient.instance.dio.post(
        '/api/auth/request-password-reset',
        data: {'email': _emailCtrl.text.trim()},
      );
      if (!mounted) return;
      setState(() {
        _loading = false;
        _sent = true;
      });
    } on DioException catch (error) {
      if (!mounted) return;
      final data = error.response?.data;
      final serverMessage = data is Map ? data['error'] : null;
      setState(() {
        _loading = false;
        _error = serverMessage is String && serverMessage.isNotEmpty
            ? serverMessage
            : t(lang, 'resetEmailFailed');
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = t(lang, 'resetEmailFailed');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    return Scaffold(
      body: AppGradientBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final available = constraints.maxHeight;
              final minHeight = !available.isFinite || available < 12
                  ? 0.0
                  : available - 12;
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: minHeight),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              icon: const BackIcon(size: 20),
                              tooltip: t(lang, 'back'),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        const AppLogo(size: 48),
                        const SizedBox(height: 16),
                        Text(
                          _sent
                              ? t(lang, 'checkYourEmail')
                              : t(lang, 'forgotPasswordTitle'),
                          style: Theme.of(context).textTheme.displayMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _sent
                              ? t(lang, 'resetLinkSent')
                              : t(lang, 'forgotPasswordPrompt'),
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 28),
                        if (_sent) ...[
                          Text(
                            t(lang, 'resetLinkHint'),
                            style: Theme.of(context).textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 28),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.gold,
                              side: BorderSide(
                                color: AppColors.gold,
                                width: 1.4,
                              ),
                              minimumSize: const Size.fromHeight(52),
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(t(lang, 'backToSignIn')),
                          ),
                        ] else ...[
                          AuthField(
                            label: t(lang, 'email'),
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _submit(),
                            validator: (v) => (v == null || !v.contains('@'))
                                ? t(lang, 'enterValidEmail')
                                : null,
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 16),
                            Text(
                              _error!,
                              style: const TextStyle(
                                color: AppColors.error,
                                fontSize: 13,
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: _loading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.gold,
                              foregroundColor: AppColors.onGold,
                              minimumSize: const Size.fromHeight(52),
                            ),
                            child: _loading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator.adaptive(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.black,
                                      ),
                                    ),
                                  )
                                : Text(t(lang, 'sendResetLink')),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
