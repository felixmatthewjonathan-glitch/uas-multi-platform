class AssetModel {
  final int id;
  final int typeId;
  final String namaAset;
  final String spesifikasi;
  final String tahunBeli;
  final String? namaTipe;

  AssetModel({
    required this.id,
    required this.typeId,
    required this.namaAset,
    required this.spesifikasi,
    required this.tahunBeli,
    this.namaTipe,
  });

  factory AssetModel.fromJson(Map<String, dynamic> json) {
    return AssetModel(
      id: json['id'],
      typeId: json['type_id'],
      namaAset: json['nama_aset'],
      spesifikasi: json['spesifikasi'],
      tahunBeli: json['tahun_beli'].toString(),
      namaTipe: json['nama_tipe'], // from JOIN
    );
  }
}

class TypeModel {
  final int id;
  final String namaTipe;

  TypeModel({required this.id, required this.namaTipe});

  factory TypeModel.fromJson(Map<String, dynamic> json) {
    return TypeModel(
      id: json['id'],
      namaTipe: json['nama_tipe'],
    );
  }
}
