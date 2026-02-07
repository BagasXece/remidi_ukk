import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:peminjaman_alat_app/bloc/auth/auth_bloc.dart';
import 'package:peminjaman_alat_app/core/design_system/app_colors.dart';
import 'package:peminjaman_alat_app/core/widgets/app_card.dart';
import 'package:peminjaman_alat_app/core/widgets/status_badge.dart';
import 'package:peminjaman_alat_app/features/peminjaman/bloc/peminjaman_bloc.dart';
import 'package:peminjaman_alat_app/features/peminjaman/bloc/peminjaman_event.dart';
import 'package:peminjaman_alat_app/features/peminjaman/bloc/peminjaman_state.dart';
import 'package:peminjaman_alat_app/features/peminjaman/domain/entities/peminjaman.dart';
import 'package:peminjaman_alat_app/features/peminjaman/domain/entities/peminjaman_status.dart';

class RiwayatPeminjamanPage extends StatefulWidget {
  const RiwayatPeminjamanPage({Key? key}) : super(key: key);

  @override
  State<RiwayatPeminjamanPage> createState() => _RiwayatPeminjamanPageState();
}

class _RiwayatPeminjamanPageState extends State<RiwayatPeminjamanPage> {
  final _searchController = TextEditingController();
  PeminjamanStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final authState = context.read<AuthBloc>().state;
    if (authState.user != null) {
      context.read<PeminjamanBloc>().add(
        LoadPeminjamanEvent(
          userId: authState.user!.isAdmin ? null : authState.user!.id,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Riwayat Peminjaman'),
        actions: [
          IconButton(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: BlocBuilder<PeminjamanBloc, PeminjamanState>(
        builder: (context, state) {
          if (state.status == PeminjamanStatusState.loading) {
            return _buildLoadingState();
          }

          if (state.status == PeminjamanStatusState.failure) {
            return _buildErrorState(state.errorMessage ?? 'Gagal memuat data');
          }

          final allPeminjaman = state.peminjamanList;
          final filteredList = _filterData(allPeminjaman);

          return Column(
            children: [
              _buildFilterSection(),
              Expanded(
                child: filteredList.isEmpty
                    ? _buildEmptyState()
                    : _buildList(filteredList),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Cari kode peminjaman...',
              prefixIcon: const Icon(Icons.search_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: AppColors.background,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildStatusChip(null, 'Semua'),
                ...PeminjamanStatus.values.map(
                  (status) => _buildStatusChip(status, status.displayName),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(PeminjamanStatus? status, String label) {
    final isSelected = _selectedStatus == status;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (val) =>
            setState(() => _selectedStatus = val ? status : null),
        selectedColor: AppColors.primary.withOpacity(0.1),
        checkmarkColor: AppColors.primary,
        labelStyle: TextStyle(
          color: isSelected ? AppColors.primary : AppColors.textSecondary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  List<Peminjaman> _filterData(List<Peminjaman> list) {
    return list.where((p) {
      final matchesSearch = p.kodePeminjaman.toLowerCase().contains(
        _searchController.text.toLowerCase(),
      );
      final matchesStatus =
          _selectedStatus == null || p.status == _selectedStatus;
      return matchesSearch && matchesStatus;
    }).toList();
  }

  Widget _buildList(List<Peminjaman> list) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final peminjaman = list[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AppCard(
            onTap: () {
              // Detail logic or expand card
            },
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: peminjaman.status.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    peminjaman.status.icon,
                    color: peminjaman.status.color,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        peminjaman.kodePeminjaman,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${peminjaman.totalItems} Alat • ${DateFormat('dd MMM yyyy').format(peminjaman.createdAt)}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(
                  label: peminjaman.status.displayName,
                  color: peminjaman.status.color,
                  backgroundColor: peminjaman.status.backgroundColor,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.assignment_late_outlined,
            size: 64,
            color: AppColors.textHint.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'Tidak ada riwayat peminjaman',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 64,
            color: AppColors.error,
          ),
          const SizedBox(height: 16),
          Text(message, style: const TextStyle(color: AppColors.error)),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _loadData, child: const Text('Coba Lagi')),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
