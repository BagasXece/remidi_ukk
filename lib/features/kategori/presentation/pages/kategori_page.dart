import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peminjaman_alat_app/bloc/auth/auth_bloc.dart';
import 'package:peminjaman_alat_app/bloc/auth/auth_state.dart';
import '../../domain/entities/kategori.dart';
import '../../domain/entities/sub_kategori.dart';
import '../bloc/kategori_bloc.dart';
import '../bloc/kategori_event.dart';
import '../bloc/kategori_state.dart';
import '../widgets/kategori_list_widget.dart';
import '../widgets/kategori_form_widget.dart';
import '../widgets/sub_kategori_list_widget.dart';
import '../widgets/sub_kategori_form_widget.dart';
import '../dialogs/confirm_dialog.dart';
import '../dialogs/success_dialog.dart';

class KategoriPage extends StatefulWidget {
  const KategoriPage({Key? key}) : super(key: key);

  @override
  _KategoriPageState createState() => _KategoriPageState();
}

class _KategoriPageState extends State<KategoriPage> {
  final _kategoriSearchController = TextEditingController();
  final _subKategoriSearchController = TextEditingController();
  String _kategoriSearchQuery = '';
  String _subKategoriSearchQuery = '';
  bool _showKategoriForm = false;
  bool _showSubKategoriForm = false;
  String? _selectedKategoriId;
  String? _selectedSubKategoriId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    context.read<KategoriBloc>().add(const LoadCombinedDataEvent());
  }

  void _handleKategoriSearch(String query) {
    setState(() {
      _kategoriSearchQuery = query.toLowerCase();
    });
  }

  void _handleSubKategoriSearch(String query) {
    setState(() {
      _subKategoriSearchQuery = query.toLowerCase();
    });
  }

  void _showCreateKategoriForm() {
    setState(() {
      _showKategoriForm = true;
      _selectedKategoriId = null;
      _showSubKategoriForm = false;
    });
  }

  void _showEditKategoriForm(String kategoriId) {
    final state = context.read<KategoriBloc>().state;
    // Verify exists
    if (!state.kategoriList.any((k) => k.id == kategoriId)) {
      throw Exception('Kategori tidak ditemukan');
    }

    setState(() {
      _showKategoriForm = true;
      _selectedKategoriId = kategoriId;
      _showSubKategoriForm = false;
    });
  }

  void _hideKategoriForm() {
    setState(() {
      _showKategoriForm = false;
      _selectedKategoriId = null;
    });
  }

  void _showCreateSubKategoriForm() {
    if (context.read<KategoriBloc>().state.kategoriList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak ada kategori. Buat kategori terlebih dahulu.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _showSubKategoriForm = true;
      _selectedSubKategoriId = null;
      _showKategoriForm = false;
    });
  }

  void _showEditSubKategoriForm(String subKategoriId) {
    final state = context.read<KategoriBloc>().state;
    // Verify exists
    if (!state.subKategoriList.any((s) => s.id == subKategoriId)) {
      throw Exception('Sub kategori tidak ditemukan');
    }

    setState(() {
      _showSubKategoriForm = true;
      _selectedSubKategoriId = subKategoriId;
      _showKategoriForm = false;
    });
  }

  void _hideSubKategoriForm() {
    setState(() {
      _showSubKategoriForm = false;
      _selectedSubKategoriId = null;
    });
  }

  void _showDeleteKategoriDialog(String id, String nama, int subKategoriCount) {
    if (subKategoriCount > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Tidak bisa menghapus kategori "$nama" karena memiliki $subKategoriCount sub kategori',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => ConfirmDialog(
        title: 'Hapus Kategori',
        message: 'Apakah Anda yakin ingin menghapus kategori "$nama"?',
        onConfirm: () {
          context.read<KategoriBloc>().add(DeleteKategoriEvent(id));
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Kategori "$nama" berhasil dihapus'),
              backgroundColor: Colors.green,
            ),
          );
        },
      ),
    );
  }

  void _showDeleteSubKategoriDialog(String id, String nama, int alatCount) {
    if (alatCount > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Tidak bisa menghapus sub kategori "$nama" karena memiliki $alatCount alat',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => ConfirmDialog(
        title: 'Hapus Sub Kategori',
        message: 'Apakah Anda yakin ingin menghapus sub kategori "$nama"?',
        onConfirm: () {
          context.read<KategoriBloc>().add(DeleteSubKategoriEvent(id));
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Sub kategori "$nama" berhasil dihapus'),
              backgroundColor: Colors.green,
            ),
          );
        },
      ),
    );
  }

  List<Kategori> _filterKategori(List<Kategori> kategoriList) {
    if (_kategoriSearchQuery.isEmpty) return kategoriList;

    return kategoriList.where((kategori) {
      return kategori.nama.toLowerCase().contains(_kategoriSearchQuery) ||
          kategori.kode.toLowerCase().contains(_kategoriSearchQuery);
    }).toList();
  }

  List<SubKategori> _filterSubKategori(List<SubKategori> subKategoriList) {
    if (_subKategoriSearchQuery.isEmpty) return subKategoriList;

    return subKategoriList.where((subKategori) {
      return subKategori.nama.toLowerCase().contains(_subKategoriSearchQuery) ||
          subKategori.kode.toLowerCase().contains(_subKategoriSearchQuery) ||
          (subKategori.kategoriNama?.toLowerCase().contains(
                _subKategoriSearchQuery,
              ) ??
              false);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Kategori')),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, authState) {
          // Remove restriction - let everyone view categories
        },
        child: BlocConsumer<KategoriBloc, KategoriState>(
          listener: (context, state) {
            if (state.status == KategoriStatus.failure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage ?? 'Terjadi kesalahan'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          builder: (context, state) {
            final authState = context.read<AuthBloc>().state;
            final isAdmin = authState.isAdmin;

            if (state.status == KategoriStatus.loading &&
                !state.isCreatingKategori &&
                !state.isUpdatingKategori &&
                !state.isDeletingKategori &&
                !state.isCreatingSubKategori &&
                !state.isUpdatingSubKategori &&
                !state.isDeletingSubKategori) {
              return const Center(child: CircularProgressIndicator());
            }

            final filteredKategori = _filterKategori(state.kategoriList);
            final filteredSubKategori = _filterSubKategori(
              state.subKategoriList,
            );

            return LayoutBuilder(
              builder: (context, constraints) {
                final isMobile = constraints.maxWidth < 900;

                if (isMobile) {
                  return DefaultTabController(
                    length: 2,
                    child: Column(
                      children: [
                        // Header Card (Simplified for mobile)
                        Card(
                          margin: const EdgeInsets.all(8.0),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Kelola Kategori',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    if (isAdmin) ...[
                                      // Simplified Buttons using Icons for mobile space
                                      IconButton(
                                        onPressed: _showKategoriForm
                                            ? null
                                            : _showCreateKategoriForm,
                                        icon: const Icon(Icons.add_box),
                                        color: Colors.blue,
                                        tooltip: 'Tambah Kategori',
                                      ),
                                      IconButton(
                                        onPressed: _showSubKategoriForm
                                            ? null
                                            : _showCreateSubKategoriForm,
                                        icon: const Icon(
                                          Icons.add_circle_outline,
                                        ),
                                        color: Colors.green,
                                        tooltip: 'Tambah Sub Kategori',
                                      ),
                                    ],
                                    const Spacer(),
                                    IconButton(
                                      icon: const Icon(Icons.refresh),
                                      onPressed: state.isLoading
                                          ? null
                                          : _loadData,
                                      tooltip: 'Refresh',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Tabs
                        Container(
                          color: Colors.white,
                          child: const TabBar(
                            labelColor: Colors.blue,
                            unselectedLabelColor: Colors.grey,
                            tabs: [
                              Tab(text: 'Kategori'),
                              Tab(text: 'Sub Kategori'),
                            ],
                          ),
                        ),

                        // Tab View
                        Expanded(
                          child: TabBarView(
                            children: [
                              // Kategori Tab
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: _buildKategoriSection(
                                  context,
                                  state,
                                  filteredKategori,
                                  isAdmin: isAdmin,
                                  isMobile: true,
                                ),
                              ),
                              // Sub Kategori Tab
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: _buildSubKategoriSection(
                                  context,
                                  state,
                                  filteredSubKategori,
                                  isAdmin: isAdmin,
                                  isMobile: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Desktop Layout
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Kelola Kategori & Sub Kategori',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Kelola hierarki kategori dan sub kategori untuk alat',
                              style: TextStyle(color: Colors.grey),
                            ),
                            if (isAdmin) ...[
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: _showKategoriForm
                                        ? null
                                        : _showCreateKategoriForm,
                                    icon: const Icon(Icons.category),
                                    label: const Text('Tambah Kategori'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blue,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  ElevatedButton.icon(
                                    onPressed: _showSubKategoriForm
                                        ? null
                                        : _showCreateSubKategoriForm,
                                    icon: const Icon(Icons.category_outlined),
                                    label: const Text('Tambah Sub Kategori'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    icon: const Icon(Icons.refresh),
                                    onPressed: state.isLoading
                                        ? null
                                        : _loadData,
                                    tooltip: 'Refresh',
                                  ),
                                ],
                              ),
                            ] else ...[
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.refresh),
                                    onPressed: state.isLoading
                                        ? null
                                        : _loadData,
                                    tooltip: 'Refresh',
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Main Content
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Kategori Section
                          Expanded(
                            flex: 1,
                            child: _buildKategoriSection(
                              context,
                              state,
                              filteredKategori,
                              isAdmin: isAdmin,
                            ),
                          ),

                          const SizedBox(width: 16),

                          // Sub Kategori Section
                          Expanded(
                            flex: 2,
                            child: _buildSubKategoriSection(
                              context,
                              state,
                              filteredSubKategori,
                              isAdmin: isAdmin,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _kategoriSearchController.dispose();
    _subKategoriSearchController.dispose();
    super.dispose();
  }

  Widget _buildKategoriSection(
    BuildContext context,
    KategoriState state,
    List<Kategori> filteredKategori, {
    bool isMobile = false,
    bool isAdmin = false,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Kategori',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _kategoriSearchController,
              onChanged: _handleKategoriSearch,
              decoration: InputDecoration(
                hintText: 'Cari kategori...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
            const SizedBox(height: 16),
            if (_showKategoriForm)
              KategoriFormWidget(
                initialKategoriId: _selectedKategoriId,
                kategoriList: state.kategoriList,
                onCancel: _hideKategoriForm,
                onSubmit: (kategori) {
                  if (_selectedKategoriId == null) {
                    context.read<KategoriBloc>().add(
                      CreateKategoriEvent(kategori),
                    );
                  } else {
                    final updatedKategori = kategori.copyWith(
                      id: _selectedKategoriId!,
                    );
                    context.read<KategoriBloc>().add(
                      UpdateKategoriEvent(updatedKategori),
                    );
                  }
                  _hideKategoriForm();
                  showDialog(
                    context: context,
                    builder: (context) => SuccessDialog(
                      title: _selectedKategoriId == null
                          ? 'Kategori Berhasil Ditambahkan'
                          : 'Kategori Berhasil Diperbarui',
                      message: _selectedKategoriId == null
                          ? 'Kategori baru telah berhasil ditambahkan.'
                          : 'Data kategori telah berhasil diperbarui.',
                    ),
                  );
                },
              )
            else
              Expanded(
                child: KategoriListWidget(
                  kategoriList: filteredKategori,
                  isLoading:
                      state.isCreatingKategori ||
                      state.isUpdatingKategori ||
                      state.isDeletingKategori,
                  isAdmin: isAdmin,
                  onEdit: _showEditKategoriForm,
                  onDelete: (id, nama, subKategoriCount) {
                    _showDeleteKategoriDialog(id, nama, subKategoriCount);
                  },
                  onRefresh: _loadData,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubKategoriSection(
    BuildContext context,
    KategoriState state,
    List<SubKategori> filteredSubKategori, {
    bool isMobile = false,
    bool isAdmin = false,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Sub Kategori',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _subKategoriSearchController,
              onChanged: _handleSubKategoriSearch,
              decoration: InputDecoration(
                hintText: 'Cari sub kategori...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
            const SizedBox(height: 16),
            if (_showSubKategoriForm)
              SubKategoriFormWidget(
                initialSubKategoriId: _selectedSubKategoriId,
                kategoriList: state.kategoriList,
                subKategoriList: state.subKategoriList,
                onCancel: _hideSubKategoriForm,
                onSubmit: (subKategori) {
                  if (_selectedSubKategoriId == null) {
                    context.read<KategoriBloc>().add(
                      CreateSubKategoriEvent(subKategori),
                    );
                  } else {
                    final updatedSubKategori = subKategori.copyWith(
                      id: _selectedSubKategoriId!,
                    );
                    context.read<KategoriBloc>().add(
                      UpdateSubKategoriEvent(updatedSubKategori),
                    );
                  }
                  _hideSubKategoriForm();
                  showDialog(
                    context: context,
                    builder: (context) => SuccessDialog(
                      title: _selectedSubKategoriId == null
                          ? 'Sub Kategori Berhasil Ditambahkan'
                          : 'Sub Kategori Berhasil Diperbarui',
                      message: _selectedSubKategoriId == null
                          ? 'Sub kategori baru telah berhasil ditambahkan.'
                          : 'Data sub kategori telah berhasil diperbarui.',
                    ),
                  );
                },
              )
            else
              Expanded(
                child: SubKategoriListWidget(
                  subKategoriList: filteredSubKategori,
                  kategoriList: state.kategoriList,
                  isLoading:
                      state.isCreatingSubKategori ||
                      state.isUpdatingSubKategori ||
                      state.isDeletingSubKategori,
                  isAdmin: isAdmin,
                  onEdit: _showEditSubKategoriForm,
                  onDelete: (id, nama, alatCount) {
                    _showDeleteSubKategoriDialog(id, nama, alatCount);
                  },
                  onRefresh: _loadData,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
