class Meja {
  final String idMeja; // Firestore document ID
  final int nomorMeja;
  final String? namaMeja;
  final String kapasitas;
  final String lokasi;
  final String status;

  Meja({
    required this.idMeja,
    required this.nomorMeja,
    this.namaMeja,
    required this.kapasitas,
    required this.lokasi,
    required this.status,
  });

  factory Meja.fromJson(Map<String, dynamic> json, {String? docId}) => Meja(
    idMeja: docId ?? json['id_meja']?.toString() ?? '',
    nomorMeja: json['nomor_meja'] ?? 0,
    namaMeja: json['nama_meja'],
    kapasitas: json['kapasitas']?.toString() ?? '2',
    lokasi: json['lokasi'] ?? 'indoor',
    status: json['status'] ?? 'available',
  );

  Map<String, dynamic> toJson() => {
    'nomor_meja': nomorMeja,
    'nama_meja': namaMeja,
    'kapasitas': kapasitas,
    'lokasi': lokasi,
    'status': status,
  };
}
