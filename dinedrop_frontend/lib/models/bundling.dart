class Bundling {
  final String idBundle; // Firestore document ID
  final String namaPaket;
  final String? deskripsi;
  final double hargaNormal;
  final double hargaDiskon;
  final double? persentaseDiskon;
  final int minOrang;
  final int? maxOrang;
  final int stok;

  Bundling({
    required this.idBundle,
    required this.namaPaket,
    this.deskripsi,
    required this.hargaNormal,
    required this.hargaDiskon,
    this.persentaseDiskon,
    required this.minOrang,
    this.maxOrang,
    required this.stok,
  });

  factory Bundling.fromJson(Map<String, dynamic> json, {String? docId}) => Bundling(
    idBundle: docId ?? json['id_bundle']?.toString() ?? '',
    namaPaket: json['nama_paket'] ?? '',
    deskripsi: json['deskripsi'],
    hargaNormal: double.parse(json['harga_normal'].toString()),
    hargaDiskon: double.parse(json['harga_diskon'].toString()),
    persentaseDiskon: json['persentase_diskon'] != null
        ? double.parse(json['persentase_diskon'].toString())
        : null,
    minOrang: json['min_orang'] ?? 1,
    maxOrang: json['max_orang'],
    stok: json['stok'] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'nama_paket': namaPaket,
    'deskripsi': deskripsi,
    'harga_normal': hargaNormal,
    'harga_diskon': hargaDiskon,
    'persentase_diskon': persentaseDiskon,
    'min_orang': minOrang,
    'max_orang': maxOrang,
    'stok': stok,
  };
}
