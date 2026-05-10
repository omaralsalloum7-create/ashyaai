import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:ashyaai/core/constants/app_colors.dart';
import 'package:ashyaai/data/repositories/product_repository.dart';
import 'package:ashyaai/presentation/cubits/add_ad_cubit.dart';
import 'package:ashyaai/presentation/cubits/admin_cubit.dart';
import 'package:ashyaai/presentation/cubits/admin_state.dart';
import 'package:ashyaai/presentation/cubits/auth_cubit.dart';
import 'package:ashyaai/presentation/cubits/home_cubit.dart';
import 'package:ashyaai/presentation/screens/add_ad/add_ad_screen.dart';
import 'package:ashyaai/presentation/screens/admin/admin_ad_detail_screen.dart';
import 'package:ashyaai/presentation/screens/admin/admin_dashboard_screen.dart';
import 'package:ashyaai/presentation/screens/admin/admin_login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:ashyaai/presentation/screens/auth/auth_screen.dart';
import 'package:ashyaai/presentation/screens/auth/otp_screen.dart';
import 'package:ashyaai/presentation/screens/auth/phone_input_screen.dart';
import 'package:ashyaai/presentation/screens/chat/chat_list_screen.dart';
import 'package:ashyaai/presentation/screens/chat/chat_room_screen.dart';
import 'package:ashyaai/presentation/screens/home/ashyaai_designed_home.dart';
import 'package:ashyaai/presentation/screens/main_scaffold.dart';
import 'package:ashyaai/presentation/screens/profile/profile_screen.dart';
import 'package:ashyaai/presentation/screens/search/search_screen.dart';

// ─── مفتاح التنقل العام ───────────────────────────────────────────────────────
final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');

// ─── محوّل Stream → Listenable لـ GoRouter ───────────────────────────────────
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen(
      (_) => notifyListeners(),
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

// ─── بناء الـ Router ──────────────────────────────────────────────────────────
GoRouter buildRouter({
  required AuthCubit authCubit,
  required AdminCubit adminCubit,
  required Listenable refreshListenable,
}) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final isAdminAuthenticated = adminCubit.state is AdminLoaded;
      final isAuthUser =
          firebase_auth.FirebaseAuth.instance.currentUser != null;

      final isProtectedAdminRoute =
          location.startsWith('/admin') && location != '/admin/login';
      final isAdminLoginRoute = location == '/admin/login';
      final isAuthRoute = location.startsWith('/auth');

      // 1. Admin Logic
      if (isProtectedAdminRoute && !isAdminAuthenticated) {
        final redirectParam = Uri.encodeComponent(location);
        return '/admin/login?redirect_to=$redirectParam';
      }
      if (isAdminLoginRoute && isAdminAuthenticated) {
        return '/admin';
      }

      // 2. User Auth Logic
      if (!isAuthUser && !isAuthRoute && !location.startsWith('/admin')) {
        return '/auth';
      }
      if (isAuthUser && isAuthRoute) {
        return '/';
      }

      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainScaffold(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                name: 'home',
                builder: (_, __) => const AshyaaiDesignedHome(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                name: 'search',
                builder: (_, __) => const SearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/chat',
                name: 'chat',
                builder: (_, __) => const ChatListScreen(),
                routes: [
                  GoRoute(
                    path: ':chatId',
                    name: 'chat_room',
                    builder: (context, state) {
                      final chatId = state.pathParameters['chatId'];
                      if (chatId == null || chatId.isEmpty) {
                        return const Scaffold(
                          body: Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                      return ChatRoomScreen(chatId: chatId);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                name: 'profile',
                builder: (_, __) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/auth',
        name: 'auth',
        builder: (_, __) => const AuthScreen(),
      ),
      GoRoute(
        path: '/auth/phone',
        name: 'phone_input',
        builder: (_, __) => const PhoneInputScreen(),
      ),
      GoRoute(
        path: '/auth/otp',
        name: 'otp',
        builder: (context, state) {
          final phone = state.uri.queryParameters['phone'];
          final vid = state.uri.queryParameters['vid'];

          if (phone == null || phone.isEmpty || vid == null || vid.isEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _rootNavigatorKey.currentContext?.goNamed('phone_input');
            });
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return OtpScreen(phoneNumber: phone, verificationId: vid);
        },
      ),
      GoRoute(
        path: '/add-ad',
        name: 'add_ad',
        builder: (context, __) => BlocProvider<AddAdCubit>(
          create: (ctx) => AddAdCubit(ctx.read<ProductRepository>()),
          child: const AddAdScreen(),
        ),
      ),
      GoRoute(
        path: '/admin/login',
        name: 'admin_login',
        builder: (_, __) => const AdminLoginScreen(),
      ),
      GoRoute(
        path: '/admin',
        name: 'admin_dashboard',
        builder: (_, __) => const AdminDashboardScreen(),
        routes: [
          GoRoute(
            path: 'ad/:id',
            name: 'admin_ad_detail',
            builder: (context, state) {
              final adId = state.pathParameters['id'];

              if (adId == null || adId.isEmpty) {
                return _RouteErrorScreen(
                  message: 'المعرّف المرجعي للإعلان مفقود.',
                  onRetry: () => context.goNamed('admin_dashboard'),
                );
              }

              return AdminAdDetailScreen(adId: adId);
            },
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => _RouteErrorScreen(
      message: 'الصفحة غير موجودة: ${state.matchedLocation}',
      onRetry: () => context.goNamed('home'),
    ),
  );
}

// ─── شاشة خطأ التنقل ─────────────────────────────────────────────────────────
class _RouteErrorScreen extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _RouteErrorScreen({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('خطأ في التوجيه')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.broken_image_outlined,
                size: 80,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 24),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                icon: const Icon(Icons.home_rounded),
                label: const Text('العودة للرئيسية'),
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Widget الجذري ───────────────────────────────────────────────────────────
class AshyaaiApp extends StatefulWidget {
  const AshyaaiApp({super.key});

  @override
  State<AshyaaiApp> createState() => _AshyaaiAppState();
}

class _AshyaaiAppState extends State<AshyaaiApp> {
  late final ProductRepository _productRepository;
  late final GoRouter _router;
  late final AuthCubit _authCubit;
  late final AdminCubit _adminCubit;
  late final Listenable _refreshListenable;
  late final GoRouterRefreshStream _authRefresh;
  late final GoRouterRefreshStream _adminRefresh;

  @override
  void initState() {
    super.initState();
    _productRepository = ProductRepository();
    _authCubit = AuthCubit();
    _adminCubit = AdminCubit(_productRepository);

    _authRefresh = GoRouterRefreshStream(_authCubit.stream);
    _adminRefresh = GoRouterRefreshStream(_adminCubit.stream);
    _refreshListenable = Listenable.merge([_authRefresh, _adminRefresh]);

    _router = buildRouter(
      authCubit: _authCubit,
      adminCubit: _adminCubit,
      refreshListenable: _refreshListenable,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _authRefresh.dispose();
    _adminRefresh.dispose();
    _authCubit.close();
    _adminCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ProductRepository>.value(
          value: _productRepository,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<HomeCubit>(
            create: (ctx) =>
                HomeCubit(ctx.read<ProductRepository>())..loadProducts(),
          ),
          BlocProvider<AuthCubit>.value(value: _authCubit),
          BlocProvider<AdminCubit>.value(value: _adminCubit),
        ],
        child: MaterialApp.router(
          title: 'أشيائي',
          debugShowCheckedModeBanner: false,
          routerConfig: _router,
          themeMode: ThemeMode.dark,
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: AppColors.darkBg,
            textTheme: GoogleFonts.cairoTextTheme(ThemeData.dark().textTheme),
            colorScheme: const ColorScheme.dark(
              primary: AppColors.darkAccent,
              surface: AppColors.darkCard,
            ),
          ),
          locale: const Locale('ar'),
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('ar')],
          builder: (context, child) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            );
          },
          theme: ThemeData(
            primaryColor: AppColors.primary,
            scaffoldBackgroundColor: const Color(0xFF1a1a1a),
            useMaterial3: true,
            textTheme: GoogleFonts.cairoTextTheme(ThemeData.light().textTheme),
            appBarTheme: const AppBarTheme(
              centerTitle: true,
              elevation: 0,
            ),
            bottomNavigationBarTheme: const BottomNavigationBarThemeData(
              selectedItemColor: AppColors.darkAccent,
              selectedIconTheme: IconThemeData(color: Color(0xFFF97316)),
              unselectedItemColor: AppColors.darkTextSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
