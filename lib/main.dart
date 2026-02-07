import 'package:peminjaman_alat_app/core/design_system/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peminjaman_alat_app/bloc/auth/auth_event.dart';
import 'package:peminjaman_alat_app/features/denda_tarif/presentation/pages/denda_tarif_page.dart';
import 'package:peminjaman_alat_app/bloc/auth/auth_state.dart';
import 'package:peminjaman_alat_app/features/peminjaman/bloc/peminjaman_bloc.dart';
import 'package:peminjaman_alat_app/features/peminjaman/bloc/peminjaman_event.dart';
import 'package:peminjaman_alat_app/features/peminjaman/presentation/pages/peminjaman_page.dart';
import 'package:peminjaman_alat_app/features/persetujuan/bloc/persetujuan_bloc.dart';
import 'package:peminjaman_alat_app/features/persetujuan/bloc/persetujuan_event.dart';
import 'package:peminjaman_alat_app/features/pengembalian/bloc/pengembalian_bloc.dart';
import 'package:peminjaman_alat_app/features/pengembalian/bloc/pengembalian_event.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'config/supabase_config.dart';
import 'bloc/auth/auth_bloc.dart';
import 'bloc/bloc_observer.dart';
import 'repositories/auth_repository.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';

import 'injection_container.dart' as di;
import 'features/alat/presentation/bloc/alat_bloc.dart';
import 'features/alat/presentation/bloc/alat_event.dart';
import 'features/alat/presentation/pages/alat_page.dart';
import 'features/kategori/presentation/bloc/kategori_bloc.dart';
import 'features/kategori/presentation/bloc/kategori_event.dart';
import 'features/kategori/presentation/pages/kategori_page.dart';
import 'features/user/presentation/bloc/user_bloc.dart';
import 'features/user/presentation/pages/user_page.dart';
import 'features/peminjaman/presentation/pages/buat_peminjaman_page.dart';
import 'features/peminjaman/presentation/pages/riwayat_peminjaman_page.dart';
import 'features/persetujuan/presentation/pages/persetujuan_page.dart';
import 'features/pengembalian/presentation/pages/pengembalian_page.dart';
import 'modules/reports/views/report_dashboard.dart';
import 'features/monitoring/presentation/pages/monitoring_dashboard_page.dart'; // Add this line

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await SupabaseConfig.initialize();

  // Initialize SharedPreferences
  await SharedPreferences.getInstance();

  // Initialize Dependency Injection
  await di.init();

  // Set BLoC observer
  Bloc.observer = SimpleBlocObserver();

  runApp(const PeminjamanAlatApp());
}

class PeminjamanAlatApp extends StatelessWidget {
  const PeminjamanAlatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [RepositoryProvider(create: (context) => AuthRepository())],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            lazy: false,
            create: (context) =>
                AuthBloc(authRepository: context.read<AuthRepository>())
                  ..add(AuthCheckStatus()),
          ),
          BlocProvider(
            lazy: false,
            create: (context) =>
                di.getIt<AlatBloc>()..add(const LoadAlatEvent()),
          ),
          BlocProvider(
            lazy: false,
            create: (context) =>
                di.getIt<KategoriBloc>()..add(const LoadCombinedDataEvent()),
          ),
          BlocProvider(
            lazy: false,
            create: (context) =>
                di.getIt<PeminjamanBloc>()..add(const LoadPeminjamanEvent()),
          ),
          BlocProvider(
            create: (context) => di.getIt<PersetujuanBloc>()
              ..add(const LoadPeminjamanMenungguEvent())
              ..add(const LoadApprovalStatsEvent()),
          ),
          BlocProvider(
            create: (context) => di.getIt<PengembalianBloc>()
              ..add(const LoadPeminjamanAktifEvent())
              ..add(const LoadPengembalianStatsEvent()),
          ),
          BlocProvider(create: (context) => di.getIt<UserBloc>()),
        ],
        child: MaterialApp(
          title: 'Sistem Peminjaman Alat',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          initialRoute: '/',
          routes: {
            '/': (context) => _buildInitialScreen(context),
            '/login': (context) => const LoginPage(),
            '/home': (context) => const HomePage(),
            '/alat': (context) => const AlatPage(),
            '/kategori': (context) => const KategoriPage(),
            '/peminjaman': (context) => const PeminjamanAdminPage(),
            '/peminjaman/buat': (context) => const BuatPeminjamanPage(),
            '/peminjaman/riwayat': (context) => const RiwayatPeminjamanPage(),
            '/persetujuan': (context) => const PersetujuanPage(),
            '/pengembalian': (context) => const PengembalianPage(),
            '/monitoring': (context) =>
                const MonitoringDashboardPage(), // Add this line
            '/reports': (context) => const ReportDashboard(),
            '/user': (context) => const UserPage(),
            '/denda-tarif': (context) => const DendaTarifPage(),
          },
        ),
      ),
    );
  }

  Widget _buildInitialScreen(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state.status == AuthStatus.initial ||
            state.status == AuthStatus.loading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return state.isAuthenticated ? const HomePage() : const LoginPage();
      },
    );
  }
}
