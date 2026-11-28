/// Centralized route paths for GoRouter across LIKA Mobile.
abstract final class RoutePaths {
  // Onboarding & Auth
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String register = '/register';
  static const String registerSuccess = '/register-success';
  static const String forgotPassword = '/forgot-password';
  static const String verifyEmail = '/verify-email';
  static const String createPassword = '/create-password';

  // 5-Tab Main Shell
  static const String beranda = '/beranda';
  static const String jelajah = '/jelajah';
  static const String pasar = '/pasar';
  static const String pesanan = '/pesanan';
  static const String bisnis = '/bisnis';

  // Agro Tourism Sub-routes
  static const String agroMap = '/jelajah/map';
  static const String agroPromo = '/jelajah/promo';
  static const String agroDetail = '/jelajah/detail/:id';
  static String agroDetailPath(String id) => '/jelajah/detail/$id';
  static const String agroPayment = '/jelajah/payment/:id';
  static String agroPaymentPath(String id) => '/jelajah/payment/$id';
  static const String agroBookingSuccess = '/jelajah/booking-success';

  // Pasar Rakyat Sub-routes
  static const String productDetail = '/pasar/product/:id';
  static String productDetailPath(String id) => '/pasar/product/$id';
  static const String marketCart = '/pasar/cart';
  static const String marketSuccess = '/pasar/success';

  // Order Tracking
  static const String orderTracking = '/pesanan/lacak/:resi';
  static String orderTrackingPath(String resi) => '/pesanan/lacak/$resi';

  // Standalone Feature Routes (Push navigation from Homepage quick tiles)
  static const String agroTourismPage = '/feature/agro-tourism';
  static const String pasarPage = '/feature/pasar';
  static const String umkmPage = '/feature/umkm';
  static const String games = '/games';
  static const String gamesArena = '/games/arena';
  static const String gamesCatch = '/games/catch';
  static const String gamesBasket = '/games/keranjang';
  static const String donasi = '/donasi';
  static const String agroAi = '/agro-ai';
}
