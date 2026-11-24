import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
import 'main_shell.dart';
import 'route_names.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: RoutePaths.splash,
    routes: [
      GoRoute(
        path: RoutePaths.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RoutePaths.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: RoutePaths.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: RoutePaths.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RoutePaths.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: RoutePaths.registerSuccess,
        builder: (context, state) => const RegisterSuccessScreen(),
      ),
      GoRoute(
        path: RoutePaths.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: RoutePaths.verifyEmail,
        builder: (context, state) => const VerifyEmailScreen(),
      ),
      GoRoute(
        path: RoutePaths.createPassword,
        builder: (context, state) => const CreatePasswordScreen(),
      ),

      // 5-Tab Main Shell matching LIKA Figma Bottom Bar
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
        builder: (context, state) => const AgroMapScreen(),
      ),
      GoRoute(
        path: RoutePaths.agroPromo,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const PromoPackagesScreen(),
      ),
      GoRoute(
        path: RoutePaths.agroDetail,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => PackageDetailScreen(
          destinationId: state.pathParameters['id'] ?? 'kebun-cak-ka',
        ),
      ),
      GoRoute(
        path: RoutePaths.agroPayment,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => PaymentMethodScreen(
          destinationId: state.pathParameters['id'] ?? 'kebun-cak-ka',
        ),
      ),
      GoRoute(
        path: RoutePaths.agroBookingSuccess,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const BookingSuccessScreen(),
      ),

      // Pasar Rakyat Detail & Checkout
      GoRoute(
        path: RoutePaths.productDetail,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => ProductDetailScreen(
          productId: state.pathParameters['id'] ?? 'apel-batu',
        ),
      ),
      GoRoute(
        path: RoutePaths.marketCart,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const MarketCartScreen(),
      ),
      GoRoute(
        path: RoutePaths.marketSuccess,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const MarketSuccessScreen(),
      ),

      // Order Tracking
      GoRoute(
        path: RoutePaths.orderTracking,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => OrderTrackingScreen(
          resiCode: state.pathParameters['resi'] ?? '0112345678901234',
        ),
      ),

      // Games, Donasi & Agro AI
      GoRoute(
        path: RoutePaths.games,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const GamesHomeScreen(),
      ),
      GoRoute(
        path: RoutePaths.gamesArena,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const GameArenaScreen(),
      ),
      GoRoute(
        path: RoutePaths.gamesCatch,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CatchApelmonScreen(),
      ),
      GoRoute(
        path: RoutePaths.gamesBasket,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const GameBasketScreen(),
      ),
      GoRoute(
        path: RoutePaths.donasi,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const DonationScreen(),
      ),
      GoRoute(
        path: RoutePaths.agroAi,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AgroAiScreen(),
      ),
    ],
  );
});
