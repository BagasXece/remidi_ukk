import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:peminjaman_alat_app/core/design_system/app_colors.dart';
import 'package:peminjaman_alat_app/core/widgets/app_card.dart';
import 'package:peminjaman_alat_app/core/widgets/app_button.dart';
import 'package:peminjaman_alat_app/core/widgets/status_badge.dart';
import 'package:peminjaman_alat_app/features/peminjaman/bloc/peminjaman_bloc.dart';
import 'package:peminjaman_alat_app/features/peminjaman/bloc/peminjaman_event.dart';
import 'package:peminjaman_alat_app/features/peminjaman/bloc/peminjaman_state.dart';
import 'package:peminjaman_alat_app/models/user_model.dart';
import '../../domain/entities/peminjaman.dart';
import '../../domain/entities/peminjaman_item.dart';
import '../../domain/entities/peminjaman_status.dart';
import 'peminjaman_item_form_widget.dart';

class PeminjamanFormWidget extends StatefulWidget {
  final Peminjaman? initialPeminjaman;
  final VoidCallback onCancel;
  final Function(Peminjaman) onSubmit;

  const PeminjamanFormWidget({
    Key? key,
    this.initialPeminjaman,
    required this.onCancel,
    required this.onSubmit,
  }) : super(key: key);

  @override
  _PeminjamanFormWidgetState createState() => _PeminjamanFormWidgetState();
}

class _PeminjamanFormWidgetState extends State<PeminjamanFormWidget> {
  final _formKey = GlobalKey<FormState>();
  final _peminjamSearchController = TextEditingController();
  final _alatSearchController = TextEditingController();
  AppUser? _selectedUser;
  List<PeminjamanItem> _items = [];
  bool _isSubmitting = false;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    if (widget.initialPeminjaman != null) {
      final peminjaman = widget.initialPeminjaman!;
      _selectedUser = AppUser(
        id: peminjaman.peminjamId,
        email: peminjaman.peminjamEmail ?? '',
        displayName: peminjaman.peminjamNama ?? '',
        role: UserRole.peminjam,
        status: UserStatus.aktif,
        createdAt: DateTime.now(),
      );
      _items = List.from(peminjaman.items);
      _peminjamSearchController.text =
          '${_selectedUser!.displayName} (${_selectedUser!.email})';
    }
  }

  void _handlePeminjamSearch(String query) {
    if (query.length < 3) return;
    if (_searchDebounce?.isActive ?? false) _searchDebounce!.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      context.read<PeminjamanBloc>().add(SearchUsersEvent(query));
    });
  }

  void _selectUser(AppUser user) {
    setState(() {
      _selectedUser = user;
      _peminjamSearchController.text = '${user.displayName} (${user.email})';
    });
  }

  void _addItem(PeminjamanItem item) {
    if (widget.initialPeminjaman != null &&
        !widget.initialPeminjaman!.canAddItems) {
      _showErrorSnackBar(
        'Persetujuan telah diproses, item tidak bisa ditambah.',
      );
      return;
    }
    setState(() => _items.add(item));
    _alatSearchController.clear();
  }

  void _removeItem(String itemId) {
    if (widget.initialPeminjaman != null &&
        !widget.initialPeminjaman!.canRemoveItems) {
      _showErrorSnackBar(
        'Status peminjaman sudah diproses, item tidak bisa dihapus.',
      );
      return;
    }
    setState(() => _items.removeWhere((item) => item.id == itemId));
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (_selectedUser == null) {
        _showErrorSnackBar('Silakan pilih peminjam terlebih dahulu');
        return;
      }
      if (_items.isEmpty) {
        _showErrorSnackBar('Tambahkan minimal 1 item alat untuk dipinjam');
        return;
      }

      setState(() => _isSubmitting = true);

      final peminjaman = Peminjaman.create(peminjamId: _selectedUser!.id)
          .copyWith(
            id: widget.initialPeminjaman?.id ?? '',
            kodePeminjaman: widget.initialPeminjaman?.kodePeminjaman ?? '',
            status:
                widget.initialPeminjaman?.status ?? PeminjamanStatus.menunggu,
            items: _items,
            totalItems: _items.length,
          );

      widget.onSubmit(peminjaman);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PeminjamanBloc, PeminjamanState>(
      builder: (context, state) {
        return Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              const SizedBox(height: 32),
              _buildPeminjamSection(state),
              const SizedBox(height: 32),
              _buildItemsSection(),
              const SizedBox(height: 32),
              _buildSummarySection(),
              const SizedBox(height: 48),
              _buildActionButtons(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.add_task_rounded, color: AppColors.primary),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.initialPeminjaman == null
                  ? 'Peminjaman Baru'
                  : 'Ubah Data Peminjaman',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const Text(
              'Isi form di bawah untuk memproses peminjaman alat',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ],
        ),
        const Spacer(),
        if (widget.initialPeminjaman != null)
          StatusBadge(
            label: widget.initialPeminjaman!.status.displayName,
            color: widget.initialPeminjaman!.status.color,
            backgroundColor: widget.initialPeminjaman!.status.backgroundColor,
          ),
      ],
    );
  }

  Widget _buildPeminjamSection(PeminjamanState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Data Peminjam',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _peminjamSearchController,
          decoration: InputDecoration(
            hintText: 'Cari Nama atau Email Peminjam...',
            prefixIcon: const Icon(Icons.person_search_rounded),
            suffixIcon: _selectedUser != null
                ? IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => setState(() {
                      _selectedUser = null;
                      _peminjamSearchController.clear();
                    }),
                  )
                : null,
          ),
          onChanged: _handlePeminjamSearch,
          validator: (v) =>
              _selectedUser == null ? 'Peminjam wajib dipilih' : null,
        ),
        if (state.userSearchResults != null &&
            state.userSearchResults!.isNotEmpty &&
            _selectedUser == null)
          AppCard(
            padding: EdgeInsets.zero,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 200),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: state.userSearchResults!.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final user = state.userSearchResults![index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      child: Text(
                        user.displayName[0],
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      user.displayName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      user.email,
                      style: const TextStyle(fontSize: 12),
                    ),
                    onTap: () => _selectUser(user),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildItemsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Item Alat yang Dipinjam',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            StatusBadge(
              label: '${_items.length} Alat',
              color: AppColors.primary,
              backgroundColor: AppColors.primary.withOpacity(0.1),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_items.isEmpty)
          AppCard(
            child: const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      color: AppColors.textHint,
                      size: 40,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Belum ada alat yang ditambahkan',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = _items[index];
              return _buildItemCard(item);
            },
          ),
        const SizedBox(height: 24),
        PeminjamanItemFormWidget(
          onAddItem: _addItem,
          peminjamanId: widget.initialPeminjaman?.id ?? '',
          canAddItems: widget.initialPeminjaman?.canAddItems ?? true,
          existingAlatIds: _items.map((item) => item.alatId).toList(),
        ),
      ],
    );
  }

  Widget _buildItemCard(PeminjamanItem item) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.handyman_rounded,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.alatNama ?? 'Alat Tidak Dikenal',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      item.alatKode ?? 'Kode tidak tersedia',
                      style: const TextStyle(
                        color: AppColors.textHint,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.event_note_rounded,
                      size: 14,
                      color: AppColors.textHint,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Hingga: ${DateFormat('dd MMM yyyy').format(item.jatuhTempo)}',
                      style: const TextStyle(
                        color: AppColors.textHint,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _removeItem(item.id),
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.error,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection() {
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ringkasan Peminjaman',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 16),
          _buildSummaryRow('Peminjam', _selectedUser?.displayName ?? '-'),
          const Divider(height: 24),
          _buildSummaryRow('Total Item Alat', '${_items.length} Alat'),
          const Divider(height: 24),
          _buildSummaryRow(
            'Status Awal',
            widget.initialPeminjaman?.status.displayName ??
                'Menunggu Persetujuan',
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: AppButton(
            label: 'Batalkan',
            isOutlined: true,
            onPressed: widget.onCancel,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: AppButton(
            label: widget.initialPeminjaman == null
                ? 'Proses Peminjaman'
                : 'Update Data',
            onPressed: _isSubmitting ? null : _submitForm,
            isLoading: _isSubmitting,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _peminjamSearchController.dispose();
    _alatSearchController.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }
}
