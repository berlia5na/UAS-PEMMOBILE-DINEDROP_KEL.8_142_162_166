class Payment {
  final String idPayment; // Firestore document ID
  final String idReservasi; // Firestore reservasi document ID
  final String kodePembayaran;
  final double jumlahDp;
  final double totalTagihan;
  final double sisaTagihan;
  final String metodePembayaran;
  final String statusPembayaran;
  final String? buktiPembayaran;
  final String? catatan;
  final String? tanggalPembayaran;
  final String? batasPembayaran;

  Payment({
    required this.idPayment,
    required this.idReservasi,
    required this.kodePembayaran,
    required this.jumlahDp,
    required this.totalTagihan,
    required this.sisaTagihan,
    required this.metodePembayaran,
    required this.statusPembayaran,
    this.buktiPembayaran,
    this.catatan,
    this.tanggalPembayaran,
    this.batasPembayaran,
  });

  factory Payment.fromJson(Map<String, dynamic> json, {String? docId}) => Payment(
    idPayment: docId ?? json['id_payment']?.toString() ?? '',
    idReservasi: json['id_reservasi']?.toString() ?? '',
    kodePembayaran: json['kode_pembayaran'] ?? '',
    jumlahDp: double.parse(json['jumlah_dp'].toString()),
    totalTagihan: double.parse(json['total_tagihan'].toString()),
    sisaTagihan: double.parse(json['sisa_tagihan'].toString()),
    metodePembayaran: json['metode_pembayaran'] ?? '',
    statusPembayaran: json['status_pembayaran'] ?? 'menunggu',
    buktiPembayaran: json['bukti_pembayaran'],
    catatan: json['catatan'],
    tanggalPembayaran: json['tanggal_pembayaran'],
    batasPembayaran: json['batas_pembayaran'],
  );

  bool get isMenunggu => statusPembayaran == 'menunggu';
  bool get isDpDibayar => statusPembayaran == 'dp_dibayar';
  bool get isLunas => statusPembayaran == 'lunas';
  bool get isGagal => statusPembayaran == 'gagal';
}
