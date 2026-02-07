import 'package:peminjaman_alat_app/features/alat/domain/entities/alat.dart';

class AlatModel extends Alat {
  const AlatModel({
    required String id,
    required String kode,
    required String nama,
    required String subKategoriId,
    String? subKategoriNama,
    String? kategoriNama,
    required KondisiAlat kondisi,
    required StatusAlat status,
    required int hargaPerkiraan,
    String? lokasi,
    String? fotoUrl,
    required DateTime createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    String? deletedBy,
  }) : super(
         id: id,
         kode: kode,
         nama: nama,
         subKategoriId: subKategoriId,
         subKategoriNama: subKategoriNama,
         kategoriNama: kategoriNama,
         kondisi: kondisi,
         status: status,
         hargaPerkiraan: hargaPerkiraan,
         lokasi: lokasi,
         fotoUrl: fotoUrl,
         createdAt: createdAt,
         updatedAt: updatedAt,
         deletedAt: deletedAt,
         deletedBy: deletedBy,
       );
}
