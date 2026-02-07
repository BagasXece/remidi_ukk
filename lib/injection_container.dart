import 'package:get_it/get_it.dart';
import 'package:peminjaman_alat_app/features/peminjaman/bloc/peminjaman_bloc.dart';
import 'package:peminjaman_alat_app/features/persetujuan/bloc/persetujuan_bloc.dart';
import 'package:peminjaman_alat_app/features/persetujuan/data/repositories/persetujuan_repository.dart';
import 'package:peminjaman_alat_app/features/pengembalian/bloc/pengembalian_bloc.dart';
import 'package:peminjaman_alat_app/features/pengembalian/data/repositories/pengembalian_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'features/alat/data/datasources/alat_remote_data_source.dart';
import 'features/alat/data/repositories/alat_repository_impl.dart';
import 'features/alat/domain/repositories/alat_repository.dart';
import 'features/alat/presentation/bloc/alat_bloc.dart';
import 'features/kategori/data/datasources/kategori_remote_data_source.dart';
import 'features/kategori/data/repositories/kategori_repository_impl.dart';
import 'features/kategori/domain/repositories/kategori_repository.dart';
import 'features/kategori/domain/usecases/create_kategori.dart';
import 'features/kategori/domain/usecases/create_sub_kategori.dart';
import 'features/kategori/domain/usecases/delete_kategori.dart';
import 'features/kategori/domain/usecases/delete_sub_kategori.dart';
import 'features/kategori/domain/usecases/get_kategori.dart';
import 'features/kategori/domain/usecases/get_sub_kategori.dart';
import 'features/kategori/domain/usecases/update_kategori.dart';
import 'features/kategori/domain/usecases/update_sub_kategori.dart';

// Denda Tarif Feature
import 'features/denda_tarif/data/datasources/denda_tarif_remote_data_source.dart';
import 'features/denda_tarif/data/repositories/denda_tarif_repository_impl.dart';
import 'features/denda_tarif/domain/repositories/denda_tarif_repository.dart';
import 'features/denda_tarif/domain/usecases/create_denda_tarif.dart';
import 'features/denda_tarif/domain/usecases/delete_denda_tarif.dart';
import 'features/denda_tarif/domain/usecases/get_denda_tarif.dart';
import 'features/denda_tarif/domain/usecases/update_denda_tarif.dart';
import 'features/denda_tarif/presentation/bloc/denda_tarif_bloc.dart';
import 'features/kategori/presentation/bloc/kategori_bloc.dart';
import 'features/alat/domain/usecases/create_alat.dart';
import 'features/alat/domain/usecases/delete_alat.dart';
import 'features/alat/domain/usecases/get_alat.dart';
import 'features/alat/domain/usecases/get_alat_by_id.dart';
import 'features/alat/domain/usecases/update_alat.dart';
import 'features/alat/domain/usecases/upload_foto.dart';
import 'features/alat/domain/usecases/create_bulk_alat.dart';
import 'features/peminjaman/data/datasources/peminjaman_remote_data_source.dart';
import 'features/peminjaman/data/repositories/peminjaman_repository_impl.dart';
import 'features/peminjaman/domain/repositories/peminjaman_repository.dart';
import 'features/peminjaman/domain/usecases/create_peminjaman.dart';
import 'features/peminjaman/domain/usecases/delete_peminjaman.dart';
import 'features/peminjaman/domain/usecases/get_peminjaman.dart';
import 'features/peminjaman/domain/usecases/update_peminjaman.dart';
import 'features/user/data/datasources/user_remote_data_source.dart';
import 'features/user/data/repositories/user_repository_impl.dart';
import 'features/user/domain/repositories/user_repository.dart';
import 'features/user/domain/usecases/create_user.dart';
import 'features/user/domain/usecases/delete_user.dart';
import 'features/user/domain/usecases/get_users.dart';
import 'features/user/domain/usecases/update_user.dart';
import 'features/user/presentation/bloc/user_bloc.dart';

final getIt = GetIt.instance;

Future<void> init() async {
  // Data sources
  getIt.registerLazySingleton<AlatRemoteDataSource>(
    () => AlatRemoteDataSourceImpl(supabaseClient: getIt()),
  );
  getIt.registerLazySingleton<KategoriRemoteDataSource>(
    () => KategoriRemoteDataSourceImpl(supabaseClient: getIt()),
  );
  getIt.registerLazySingleton<PeminjamanRemoteDataSource>(
    () => PeminjamanRemoteDataSourceImpl(supabaseClient: getIt()),
  );
  getIt.registerLazySingleton<UserRemoteDataSource>(
    () => UserRemoteDataSourceImpl(supabaseClient: getIt()),
  );

  // Repository
  getIt.registerLazySingleton<AlatRepository>(
    () => AlatRepositoryImpl(remoteDataSource: getIt()),
  );
  getIt.registerLazySingleton<KategoriRepository>(
    () => KategoriRepositoryImpl(remoteDataSource: getIt()),
  );
  getIt.registerLazySingleton<PeminjamanRepository>(
    () => PeminjamanRepositoryImpl(remoteDataSource: getIt()),
  );
  getIt.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(remoteDataSource: getIt()),
  );

  // Use cases
  getIt.registerLazySingleton(() => CreateKategori(getIt()));
  getIt.registerLazySingleton(() => UpdateKategori(getIt()));
  getIt.registerLazySingleton(() => DeleteKategori(getIt()));
  getIt.registerLazySingleton(() => GetKategori(getIt()));
  getIt.registerLazySingleton(() => CreateSubKategori(getIt()));
  getIt.registerLazySingleton(() => UpdateSubKategori(getIt()));
  getIt.registerLazySingleton(() => DeleteSubKategori(getIt()));
  getIt.registerLazySingleton(() => GetSubKategori(getIt()));

  // Alat Use cases
  getIt.registerLazySingleton(() => CreateAlat(getIt()));
  getIt.registerLazySingleton(() => UpdateAlat(getIt()));
  getIt.registerLazySingleton(() => DeleteAlat(getIt()));
  getIt.registerLazySingleton(() => GetAlat(getIt()));
  getIt.registerLazySingleton(() => GetAlatById(getIt()));
  getIt.registerLazySingleton(() => UploadFoto(getIt()));
  getIt.registerLazySingleton(() => CreateBulkAlat(getIt()));

  // Peminjaman Use cases
  getIt.registerLazySingleton(() => CreatePeminjaman(getIt()));
  getIt.registerLazySingleton(() => UpdatePeminjaman(getIt()));
  getIt.registerLazySingleton(() => DeletePeminjaman(getIt()));
  getIt.registerLazySingleton(() => GetPeminjaman(getIt()));

  // User Use cases
  getIt.registerLazySingleton(() => GetUsers(getIt()));
  getIt.registerLazySingleton(() => CreateUser(getIt()));
  getIt.registerLazySingleton(() => UpdateUser(getIt()));
  getIt.registerLazySingleton(() => DeleteUser(getIt()));

  // BLoC
  getIt.registerFactory(
    () => AlatBloc(
      getAlatUseCase: getIt(),
      getAlatByIdUseCase: getIt(),
      createAlatUseCase: getIt(),
      updateAlatUseCase: getIt(),
      deleteAlatUseCase: getIt(),
      uploadFotoUseCase: getIt(),
      createBulkAlatUseCase: getIt(),
    ),
  );
  getIt.registerLazySingleton(
    () => KategoriBloc(
      kategoriRepository: getIt(),
      createKategoriUseCase: getIt(),
      updateKategoriUseCase: getIt(),
      deleteKategoriUseCase: getIt(),
      createSubKategoriUseCase: getIt(),
      updateSubKategoriUseCase: getIt(),
      deleteSubKategoriUseCase: getIt(),
    ),
  );
  getIt.registerFactory(() => PeminjamanBloc(peminjamanRepository: getIt()));
  getIt.registerFactory(
    () => UserBloc(
      getUsersUseCase: getIt(),
      createUserUseCase: getIt(),
      updateUserUseCase: getIt(),
      deleteUserUseCase: getIt(),
    ),
  );

  // External
  getIt.registerLazySingleton(() => Supabase.instance.client);

  // Persetujuan Feature
  getIt.registerLazySingleton<PersetujuanRepository>(
    () => PersetujuanRepository(),
  );
  getIt.registerFactory(() => PersetujuanBloc(repository: getIt()));

  // Pengembalian Feature
  getIt.registerLazySingleton<PengembalianRepository>(
    () => PengembalianRepository(),
  );
  getIt.registerFactory(() => PengembalianBloc(repository: getIt()));

  // Reports Module
  // Note: ReportService memerlukan userId dan userRole saat runtime,
  // jadi ReportBloc akan di-create di widget dengan context
  // Tidak perlu registrasi di sini karena ReportService perlu parameter dynamic
  // Denda Tarif Feature
  getIt.registerLazySingleton<DendaTarifRemoteDataSource>(
    () => DendaTarifRemoteDataSourceImpl(supabaseClient: getIt()),
  );
  getIt.registerLazySingleton<DendaTarifRepository>(
    () => DendaTarifRepositoryImpl(remoteDataSource: getIt()),
  );
  getIt.registerLazySingleton(() => GetDendaTarif(getIt()));
  getIt.registerLazySingleton(() => CreateDendaTarif(getIt()));
  getIt.registerLazySingleton(() => UpdateDendaTarif(getIt()));
  getIt.registerLazySingleton(() => DeleteDendaTarif(getIt()));
  getIt.registerFactory(
    () => DendaTarifBloc(
      getDendaTarif: getIt(),
      createDendaTarif: getIt(),
      updateDendaTarif: getIt(),
      deleteDendaTarif: getIt(),
    ),
  );
}
