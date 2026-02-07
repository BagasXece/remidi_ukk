import 'package:equatable/equatable.dart';
import '../../domain/entities/kategori.dart';
import '../../domain/entities/sub_kategori.dart';

enum KategoriStatus { initial, loading, success, failure }

class KategoriState extends Equatable {
  final KategoriStatus status;
  final List<Kategori> kategoriList;
  final List<SubKategori> subKategoriList;
  final Kategori? selectedKategori;
  final SubKategori? selectedSubKategori;
  final String? errorMessage;
  final bool isCreatingKategori;
  final bool isUpdatingKategori;
  final bool isDeletingKategori;
  final bool isCreatingSubKategori;
  final bool isUpdatingSubKategori;
  final bool isDeletingSubKategori;
  final String? activeTab; // 'kategori' or 'subkategori'

  const KategoriState({
    this.status = KategoriStatus.initial,
    this.kategoriList = const [],
    this.subKategoriList = const [],
    this.selectedKategori,
    this.selectedSubKategori,
    this.errorMessage,
    this.isCreatingKategori = false,
    this.isUpdatingKategori = false,
    this.isDeletingKategori = false,
    this.isCreatingSubKategori = false,
    this.isUpdatingSubKategori = false,
    this.isDeletingSubKategori = false,
    this.activeTab = 'kategori',
  });

  factory KategoriState.initial() {
    return const KategoriState(
      status: KategoriStatus.initial,
      kategoriList: [],
      subKategoriList: [],
      activeTab: 'kategori',
    );
  }

  factory KategoriState.loading() {
    return const KategoriState(status: KategoriStatus.loading);
  }

  factory KategoriState.success({
    required List<Kategori> kategoriList,
    required List<SubKategori> subKategoriList,
  }) {
    return KategoriState(
      status: KategoriStatus.success,
      kategoriList: kategoriList,
      subKategoriList: subKategoriList,
    );
  }

  factory KategoriState.failure(String errorMessage) {
    return KategoriState(
      status: KategoriStatus.failure,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    kategoriList,
    subKategoriList,
    selectedKategori,
    selectedSubKategori,
    errorMessage,
    isCreatingKategori,
    isUpdatingKategori,
    isDeletingKategori,
    isCreatingSubKategori,
    isUpdatingSubKategori,
    isDeletingSubKategori,
    activeTab,
  ];

  KategoriState copyWith({
    KategoriStatus? status,
    List<Kategori>? kategoriList,
    List<SubKategori>? subKategoriList,
    Kategori? selectedKategori,
    SubKategori? selectedSubKategori,
    String? errorMessage,
    bool? isCreatingKategori,
    bool? isUpdatingKategori,
    bool? isDeletingKategori,
    bool? isCreatingSubKategori,
    bool? isUpdatingSubKategori,
    bool? isDeletingSubKategori,
    String? activeTab,
  }) {
    return KategoriState(
      status: status ?? this.status,
      kategoriList: kategoriList ?? this.kategoriList,
      subKategoriList: subKategoriList ?? this.subKategoriList,
      selectedKategori: selectedKategori ?? this.selectedKategori,
      selectedSubKategori: selectedSubKategori ?? this.selectedSubKategori,
      errorMessage: errorMessage ?? this.errorMessage,
      isCreatingKategori: isCreatingKategori ?? this.isCreatingKategori,
      isUpdatingKategori: isUpdatingKategori ?? this.isUpdatingKategori,
      isDeletingKategori: isDeletingKategori ?? this.isDeletingKategori,
      isCreatingSubKategori:
          isCreatingSubKategori ?? this.isCreatingSubKategori,
      isUpdatingSubKategori:
          isUpdatingSubKategori ?? this.isUpdatingSubKategori,
      isDeletingSubKategori:
          isDeletingSubKategori ?? this.isDeletingSubKategori,
      activeTab: activeTab ?? this.activeTab,
    );
  }

  bool get isLoading =>
      status == KategoriStatus.loading ||
      isCreatingKategori ||
      isUpdatingKategori ||
      isDeletingKategori ||
      isCreatingSubKategori ||
      isUpdatingSubKategori ||
      isDeletingSubKategori;
}
