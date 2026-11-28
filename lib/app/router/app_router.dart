import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/agro_ai/presentation/screens/agro_ai_screen.dart';
import '../../features/agro_tourism/presentation/screens/agro_tourism_screen.dart';
import '../../features/agro_tourism/presentation/screens/package_detail_screen.dart';
import '../../features/authentication/presentation/screens/auth_screens.dart';
import '../../features/donation/presentation/screens/donation_screen.dart';
import '../../features/games/presentation/screens/games_screens.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/market/presentation/screens/market_screens.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/onboarding/presentation/screens/splash_screen.dart';
import '../../features/onboarding/presentation/screens/welcome_screen.dart';
import '../../features/orders/presentation/screens/orders_screens.dart';
import '../../features/umkm/presentation/screens/umkm_dashboard_screen.dart';
import '../theme/app_motion.dart';
import 'main_shell.dart';
import 'route_names.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

Page<void> _buildPage(
  BuildContext context,
  GoRouterState state,
  Widget child,
) {
  if (AppMotion.reduceMotion(context)) {
    return NoTransitionPage<void>(key: state.pageKey, child: child);
  }
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: AppMotion.page,
    reverseTransitionDuration: AppMotion.fast,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.easeOut,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: RoutePaths.splash,
    routes: [
      GoRoute(
        path: RoutePaths.splash,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const SplashScreen()),
      ),
      GoRoute(
        path: RoutePaths.onboarding,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const OnboardingScreen()),
      ),
      GoRoute(
        path: RoutePaths.welcome,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const WelcomeScreen()),
      ),
      GoRoute(
        path: RoutePaths.login,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const LoginScreen()),
      ),
      GoRoute(
        path: RoutePaths.register,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const RegisterScreen()),
      ),
      GoRoute(
        path: RoutePaths.registerSuccess,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const RegisterSuccessScreen()),
      ),
      GoRoute(
        path: RoutePaths.forgotPassword,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const ForgotPasswordScreen()),
      ),
      GoRoute(
        path: RoutePaths.verifyEmail,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const VerifyEmailScreen()),
      ),
      GoRoute(
        path: RoutePaths.createPassword,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const CreatePasswordScreen()),
      ),

      // 5-Tab Main Shell with docked bottom navigation bar
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.beranda,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.jelajah,
                builder: (context, state) => const AgroTourismScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.pasar,
                builder: (context, state) => const MarketScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.pesanan,
                builder: (context, state) => const OrdersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.bisnis,
                builder: (context, state) => const UmkmDashboardScreen(),
              ),
            ],
          ),
        ],
      ),

      // Agro Tourism Detail & Checkout
      GoRoute(
        path: RoutePaths.agroMap,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const AgroMapScreen()),
      ),
      GoRoute(
        path: RoutePaths.agroPromo,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const PromoPackagesScreen()),
      ),
      GoRoute(
        path: RoutePaths.agroDetail,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildPage(
          context,
          state,
          PackageDetailScreen(
            destinationId: state.pathParameters['id'] ?? 'kebun-cak-ka',
          ),
        ),
      ),
      GoRoute(
        path: RoutePaths.agroPayment,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildPage(
          context,
          state,
          PaymentMethodScreen(
            destinationId: state.pathParameters['id'] ?? 'kebun-cak-ka',
          ),
        ),
      ),
      GoRoute(
        path: RoutePaths.agroBookingSuccess,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const BookingSuccessScreen()),
      ),

      // Pasar Rakyat Detail & Checkout
      GoRoute(
        path: RoutePaths.productDetail,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildPage(
          context,
          state,
          ProductDetailScreen(
            productId: state.pathParameters['id'] ?? 'apel-batu',
          ),
        ),
      ),
      GoRoute(
        path: RoutePaths.marketCart,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const MarketCartScreen()),
      ),
      GoRoute(
        path: RoutePaths.marketSuccess,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const MarketSuccessScreen()),
      ),

      // Order Tracking
      GoRoute(
        path: RoutePaths.orderTracking,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _buildPage(
          context,
          state,
          OrderTrackingScreen(
            resiCode: state.pathParameters['resi'] ?? '0112345678901234',
          ),
        ),
      ),

      // Standalone Push Pages from Homepage 6-Menu Grid
      GoRoute(
        path: RoutePaths.agroTourismPage,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const AgroTourismScreen()),
      ),
      GoRoute(
        path: RoutePaths.pasarPage,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const MarketScreen()),
      ),
      GoRoute(
        path: RoutePaths.umkmPage,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const UmkmDashboardScreen()),
      ),

      // Games, Donasi & Agro AI
      GoRoute(
        path: RoutePaths.games,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const GamesHomeScreen()),
      ),
      GoRoute(
        path: RoutePaths.gamesArena,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const GameArenaScreen()),
      ),
      GoRoute(
        path: RoutePaths.gamesCatch,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const CatchApelmonScreen()),
      ),
      GoRoute(
        path: RoutePaths.gamesBasket,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const GameBasketScreen()),
      ),
      GoRoute(
        path: RoutePaths.donasi,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const DonationScreen()),
      ),
      GoRoute(
        path: RoutePaths.agroAi,
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            _buildPage(context, state, const AgroAiScreen()),
      ),
    ],
  );
});
