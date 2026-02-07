import 'package:peminjaman_alat_app/core/design_system/app_colors.dart';
import 'package:peminjaman_alat_app/core/widgets/app_card.dart';
import 'package:peminjaman_alat_app/core/widgets/status_badge.dart';
import 'package:peminjaman_alat_app/core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/alat.dart';

class AlatListWidget extends StatelessWidget {
  final List<Alat> alatList;
  final bool isLoading;
  final Function(Alat) onEdit;
  final Function(String, String) onDelete;
  final VoidCallback onRefresh;

  const AlatListWidget({
    Key? key,
    required this.alatList,
    required this.isLoading,
    required this.onEdit,
    required this.onDelete,
    required this.onRefresh,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 1200
            ? 4
            : (constraints.maxWidth > 800 ? 3 : 2);
        final isMobile = constraints.maxWidth < 600;

        if (isLoading && alatList.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (alatList.isEmpty) {
          return _buildEmptyState(context);
        }

        return Column(
          children: [
            // Statistics Summary
            _buildStatsHeader(context),
            const SizedBox(height: 16),

            Expanded(
              child: RefreshIndicator(
                onRefresh: () async => onRefresh(),
                child: GridView.builder(
                  padding: const EdgeInsets.all(4),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isMobile ? 1 : crossAxisCount,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    mainAxisExtent: isMobile ? 120 : 280,
                  ),
                  itemCount: alatList.length,
                  itemBuilder: (context, index) {
                    final alat = alatList[index];
                    return isMobile
                        ? _buildAlatHorizontalCard(
                            context,
                            alat,
                            currencyFormat,
                          )
                        : _buildAlatGridCard(context, alat, currencyFormat);
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 80,
            color: AppColors.textHint.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          const Text(
            'Ops! Tidak Ada Alat',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Kami tidak dapat menemukan alat yang Anda cari.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          AppButton(
            label: 'Refresh Data',
            isFullWidth: false,
            onPressed: onRefresh,
            icon: Icons.refresh_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildStatsHeader(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          _buildStatItem(
            'Total',
            alatList.length.toString(),
            AppColors.primary,
          ),
          _buildStatItem(
            'Tersedia',
            _countByStatus(StatusAlat.tersedia).toString(),
            AppColors.success,
          ),
          _buildStatItem(
            'Dipinjam',
            _countByStatus(StatusAlat.dipinjam).toString(),
            AppColors.warning,
          ),
          _buildStatItem(
            'Rusak',
            _countByKondisi(KondisiAlat.rusak).toString(),
            AppColors.error,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlatGridCard(
    BuildContext context,
    Alat alat,
    NumberFormat format,
  ) {
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => _showDetailDialog(context, alat),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Header
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    image: alat.fotoUrl != null
                        ? DecorationImage(
                            image: NetworkImage(alat.fotoUrl!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: alat.fotoUrl == null
                      ? const Icon(
                          Icons.image_not_supported_outlined,
                          size: 40,
                          color: Colors.grey,
                        )
                      : null,
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: StatusBadge(
                    label: alat.statusDisplay,
                    color: alat.statusColor,
                    backgroundColor: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
          // Content
          Expanded(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    alat.kategoriNama ?? 'Tanpa Kategori',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    alat.nama,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: AppColors.textHint,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          alat.lokasi ?? 'Lokasi tidak diatur',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        format.format(alat.hargaPerkiraan),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      _buildActionMenu(context, alat),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlatHorizontalCard(
    BuildContext context,
    Alat alat,
    NumberFormat format,
  ) {
    return AppCard(
      padding: const EdgeInsets.all(8),
      onTap: () => _showDetailDialog(context, alat),
      child: Row(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey[100],
              image: alat.fotoUrl != null
                  ? DecorationImage(
                      image: NetworkImage(alat.fotoUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: alat.fotoUrl == null
                ? const Icon(
                    Icons.image_not_supported_outlined,
                    color: Colors.grey,
                  )
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  alat.nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kode: ${alat.kode}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    StatusBadge(
                      label: alat.statusDisplay,
                      color: alat.statusColor,
                      backgroundColor: alat.statusColor.withOpacity(0.1),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      format.format(alat.hargaPerkiraan),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          _buildActionMenu(context, alat),
        ],
      ),
    );
  }

  Widget _buildActionMenu(BuildContext context, Alat alat) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert_rounded, color: AppColors.textHint),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: (value) {
        if (value == 'edit') onEdit(alat);
        if (value == 'delete') onDelete(alat.id, alat.nama);
      },
      itemBuilder: (context) => [
        if (alat.canEdit)
          const PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                Icon(Icons.edit_outlined, size: 20),
                SizedBox(width: 12),
                Text('Ubah Data'),
              ],
            ),
          ),
        if (alat.canDelete)
          const PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.error,
                  size: 20,
                ),
                SizedBox(width: 12),
                Text('Hapus Alat', style: TextStyle(color: AppColors.error)),
              ],
            ),
          ),
      ],
    );
  }

  int _countByStatus(StatusAlat status) =>
      alatList.where((a) => a.status == status).length;
  int _countByKondisi(KondisiAlat kondisi) =>
      alatList.where((a) => a.kondisi == kondisi).length;

  void _showDetailDialog(BuildContext context, Alat alat) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Bottom Sheet Indicator
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Detail Alat',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (alat.fotoUrl != null)
                AppCard(
                  padding: EdgeInsets.zero,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      alat.fotoUrl!,
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              _buildFullDetailSection(alat),
              const SizedBox(height: 32),
              AppButton(
                label: 'Ubah Data Alat',
                onPressed: () {
                  Navigator.pop(context);
                  onEdit(alat);
                },
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Tutup',
                isOutlined: true,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFullDetailSection(Alat alat) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return Column(
      children: [
        _buildDetailTile(Icons.qr_code_rounded, 'Kode Inventaris', alat.kode),
        _buildDetailTile(Icons.inventory_2_outlined, 'Nama Alat', alat.nama),
        _buildDetailTile(
          Icons.category_outlined,
          'Kategori',
          alat.kategoriNama ?? '-',
        ),
        _buildDetailTile(
          Icons.layers_outlined,
          'Sub Kategori',
          alat.subKategoriNama ?? '-',
        ),
        _buildDetailTile(
          Icons.auto_awesome_outlined,
          'Kondisi Fisik',
          alat.kondisiDisplay,
          color: alat.kondisiColor,
        ),
        _buildDetailTile(
          Icons.info_outline_rounded,
          'Status Saat Ini',
          alat.statusDisplay,
          color: alat.statusColor,
        ),
        _buildDetailTile(
          Icons.payments_outlined,
          'Harga Estimasi',
          currencyFormat.format(alat.hargaPerkiraan),
        ),
        _buildDetailTile(
          Icons.location_on_outlined,
          'Lokasi Penyimpanan',
          alat.lokasi ?? '-',
        ),
      ],
    );
  }

  Widget _buildDetailTile(
    IconData icon,
    String label,
    String value, {
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (color ?? AppColors.primary).withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color ?? AppColors.textSecondary,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 12,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
