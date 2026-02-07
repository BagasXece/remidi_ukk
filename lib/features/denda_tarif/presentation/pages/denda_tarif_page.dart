import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:peminjaman_alat_app/features/denda_tarif/domain/entities/denda_tarif.dart';
import 'package:peminjaman_alat_app/features/denda_tarif/presentation/bloc/denda_tarif_bloc.dart';
import 'package:peminjaman_alat_app/features/denda_tarif/presentation/bloc/denda_tarif_event.dart';
import 'package:peminjaman_alat_app/features/denda_tarif/presentation/bloc/denda_tarif_state.dart';
import 'package:peminjaman_alat_app/features/denda_tarif/presentation/widgets/denda_tarif_form_dialog.dart';
import 'package:peminjaman_alat_app/injection_container.dart';

class DendaTarifPage extends StatelessWidget {
  const DendaTarifPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getIt<DendaTarifBloc>()..add(const LoadDendaTarifEvent()),
      child: Scaffold(
        appBar: AppBar(title: const Text('Manajemen Denda Tarif')),
        body: BlocBuilder<DendaTarifBloc, DendaTarifState>(
          builder: (context, state) {
            if (state.status == DendaTarifStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.status == DendaTarifStatus.failure) {
              return Center(child: Text('Error: ${state.errorMessage}'));
            }

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('Sub Kategori')),
                            DataColumn(label: Text('Jenis Denda')),
                            DataColumn(label: Text('Tarif')),
                            DataColumn(label: Text('Keterangan')),
                            DataColumn(label: Text('Terakhir Update')),
                            DataColumn(label: Text('Aksi')),
                          ],
                          rows: state.dendaTarifList.map((dt) {
                            return DataRow(
                              cells: [
                                DataCell(Text(dt.subKategoriNama ?? '-')),
                                DataCell(Text(dt.jenisDenda.displayName)),
                                DataCell(Text(dt.tarifFormatted)),
                                DataCell(Text(dt.keterangan ?? '-')),
                                DataCell(
                                  Text(
                                    DateFormat(
                                      'dd/MM/yyyy HH:mm',
                                    ).format(dt.updatedAt ?? dt.createdAt),
                                  ),
                                ),
                                DataCell(
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.edit,
                                          color: Colors.blue,
                                        ),
                                        onPressed: () => _openForm(context, dt),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                        ),
                                        onPressed: () =>
                                            _confirmDelete(context, dt),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        floatingActionButton: Builder(
          builder: (context) {
            return FloatingActionButton(
              onPressed: () => _openForm(context),
              child: const Icon(Icons.add),
            );
          },
        ),
      ),
    );
  }

  void _openForm(BuildContext context, [DendaTarif? dt]) async {
    final result = await showDialog<DendaTarif>(
      context: context,
      builder: (context) => DendaTarifFormDialog(dendaTarif: dt),
    );

    if (result != null) {
      if (dt == null) {
        context.read<DendaTarifBloc>().add(CreateDendaTarifEvent(result));
      } else {
        context.read<DendaTarifBloc>().add(UpdateDendaTarifEvent(result));
      }
    }
  }

  void _confirmDelete(BuildContext context, DendaTarif dt) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Denda Tarif'),
        content: Text(
          'Apakah Anda yakin ingin menghapus tarif denda untuk ${dt.subKategoriNama} (${dt.jenisDenda.displayName})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<DendaTarifBloc>().add(DeleteDendaTarifEvent(dt.id));
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
