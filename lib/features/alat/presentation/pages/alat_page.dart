import 'package:peminjaman_alat_app/core/design_system/app_colors.dart';
import 'package:peminjaman_alat_app/core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peminjaman_alat_app/bloc/auth/auth_bloc.dart';
import 'package:peminjaman_alat_app/bloc/auth/auth_state.dart';
import 'package:peminjaman_alat_app/features/alat/domain/entities/alat.dart';
import '../bloc/alat_bloc.dart';
import '../bloc/alat_event.dart';
import '../bloc/alat_state.dart';
import '../widgets/alat_list_widget.dart';
import '../widgets/alat_form_widget.dart';
import '../dialogs/confirm_dialog.dart';
import '../dialogs/success_dialog.dart';

class AlatPage extends StatefulWidget {
  const AlatPage({Key? key}) : super(key: key);

  @override
  _AlatPageState createState() => _AlatPageState();
}

class _AlatPageState extends State<AlatPage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _showForm = false;
  Alat? _editingAlat;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    context.read<AlatBloc>().add(const LoadAlatEvent());
  }

  void _handleSearch(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
    });
  }

  void _showCreateForm() {
    setState(() {
      _showForm = true;
      _editingAlat = null;
    });
  }

  void _showEditForm(Alat alat) {
    setState(() {
      _showForm = true;
      _editingAlat = alat;
    });
  }

  void _hideForm() {
    setState(() {
      _showForm = false;
      _editingAlat = null;
    });
  }

  void _showDeleteDialog(String id, String nama) {
    showDialog(
      context: context,
      builder: (context) => ConfirmDialog(
        title: 'Hapus Alat',
        message: 'Apakah Anda yakin ingin menghapus alat "$nama"?',
        onConfirm: () {
          context.read<AlatBloc>().add(DeleteAlatEvent(id));
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Alat "$nama" berhasil dihapus'),
              backgroundColor: Colors.green,
            ),
          );
        },
      ),
    );
  }

  List<Alat> _filterAlat(List<Alat> alatList) {
    if (_searchQuery.isEmpty) return alatList;

    return alatList.where((alat) {
      return alat.nama.toLowerCase().contains(_searchQuery) ||
          alat.kode.toLowerCase().contains(_searchQuery) ||
          (alat.lokasi ?? '').toLowerCase().contains(_searchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, authState) {
        // Cek jika user bukan admin
        if (!authState.isAdmin && authState.isAuthenticated) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Akses ditolak. Hanya admin yang dapat mengelola alat.',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: BlocConsumer<AlatBloc, AlatState>(
        listener: (context, state) {
          if (state.status == AlatStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? 'Terjadi kesalahan'),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state.status == AlatStatus.success && _showForm) {
            final isEdit = _editingAlat != null;
            _hideForm();
            showDialog(
              context: context,
              builder: (context) => SuccessDialog(
                title: isEdit
                    ? 'Alat Berhasil Diperbarui'
                    : 'Alat Berhasil Ditambahkan',
                message: isEdit
                    ? 'Data alat telah berhasil diperbarui.'
                    : 'Alat baru telah berhasil ditambahkan ke sistem.',
              ),
            );
          }
        },
        builder: (context, state) {
          // Cek authorization
          final authState = context.read<AuthBloc>().state;
          if (!authState.isAdmin) {
            return const Center(
              child: Text(
                'Akses ditolak. Hanya admin yang dapat mengakses halaman ini.',
                style: TextStyle(fontSize: 16, color: Colors.red),
              ),
            );
          }

          if (state.status == AlatStatus.loading &&
              !state.isCreating &&
              !state.isUpdating &&
              !state.isDeleting) {
            return const Center(child: CircularProgressIndicator());
          }

          final filteredAlat = _filterAlat(state.alatList);

          return Scaffold(
            appBar: AppBar(title: const Text('Kelola Inventaris')),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Modern Filter & Header Section
                Container(
                  padding: const EdgeInsets.all(24.0),
                  color: AppColors.surface,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: _handleSearch,
                              decoration: const InputDecoration(
                                hintText:
                                    'Cari berdasarkan nama, kode, atau lokasi...',
                                prefixIcon: Icon(Icons.search_rounded),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          if (MediaQuery.of(context).size.width > 600)
                            AppButton(
                              label: 'Tambah Alat',
                              isFullWidth: false,
                              onPressed: _showForm ? null : _showCreateForm,
                              icon: Icons.add_box_rounded,
                            ),
                        ],
                      ),
                      if (MediaQuery.of(context).size.width <= 600) ...[
                        const SizedBox(height: 16),
                        AppButton(
                          label: 'Tambah Alat Baru',
                          onPressed: _showForm ? null : _showCreateForm,
                          icon: Icons.add_box_rounded,
                        ),
                      ],
                    ],
                  ),
                ),

                const Divider(height: 1, color: AppColors.border),

                // Form or List
                Expanded(
                  child: _showForm
                      ? SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: AlatFormWidget(
                            initialAlat: _editingAlat,
                            onCancel: _hideForm,
                            onSubmit: (alat) {
                              if (_editingAlat == null) {
                                context.read<AlatBloc>().add(
                                  CreateAlatEvent(alat),
                                );
                              } else {
                                context.read<AlatBloc>().add(
                                  UpdateAlatEvent(alat),
                                );
                              }
                            },
                          ),
                        )
                      : Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: AlatListWidget(
                            alatList: filteredAlat,
                            isLoading:
                                state.status == AlatStatus.loading ||
                                state.isCreating ||
                                state.isUpdating ||
                                state.isDeleting,
                            onEdit: _showEditForm,
                            onDelete: _showDeleteDialog,
                            onRefresh: _loadData,
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
