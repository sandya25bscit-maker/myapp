import 'package:material_ui/material_ui.dart';

import '../../state/auth_scope.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'welcome_screen.dart';
import 'widgets/warm_horizon_backdrop.dart';

enum AuthPage { welcome, login, register }

class AuthFlowScreen extends StatefulWidget {
  const AuthFlowScreen({
    super.key,
    this.initialPage = AuthPage.welcome,
  });

  final AuthPage initialPage;

  @override
  State<AuthFlowScreen> createState() => _AuthFlowScreenState();
}

class _AuthFlowScreenState extends State<AuthFlowScreen> {
  late AuthPage _page;

  @override
  void initState() {
    super.initState();
    _page = widget.initialPage;
  }

  void _goTo(AuthPage next) {
    setState(() => _page = next);
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);

    return Scaffold(
      body: WarmHorizonBackdrop(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            final slide = Tween<Offset>(
              begin: const Offset(0, 0.04),
              end: Offset.zero,
            ).animate(animation);
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(position: slide, child: child),
            );
          },
          child: switch (_page) {
            AuthPage.welcome => WelcomeScreen(
                key: const ValueKey('welcome'),
                onSignInTap: () => _goTo(AuthPage.login),
                onRegisterTap: () => _goTo(AuthPage.register),
                onOfflineEmergencyTap: auth.enterOfflineEmergencyView,
              ),
            AuthPage.login => LoginScreen(
                key: const ValueKey('login'),
                onBackToWelcome: () => _goTo(AuthPage.welcome),
                onGoToRegister: () => _goTo(AuthPage.register),
                onOfflineEmergencyTap: auth.enterOfflineEmergencyView,
              ),
            AuthPage.register => RegisterScreen(
                key: const ValueKey('register'),
                onBackToWelcome: () => _goTo(AuthPage.welcome),
                onGoToLogin: () => _goTo(AuthPage.login),
              ),
          },
        ),
      ),
    );
  }
}
