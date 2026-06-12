import 'meja.dart';
import 'bundling.dart';

class Reservasi {
  final String idReservasi; // Firestore document ID
  final String kodeReservasi;
  final String tanggal;
  final String waktuMulai;
  final String waktuSelesai;
  final int jumlahOrang;
  final String lokasiMeja;
  final String status;
  final String? request;
  final String? catatanAdmin;
  final Meja? meja;
  final Bundling? bundling;

  Reservasi({
    required this.idReservasi,
    required this.kodeReservasi,
    required this.tanggal,
    required this.waktuMulai,
    required this.waktuSelesai,
    required this.jumlahOrang,
    required this.lokasiMeja,
    required this.status,
    this.request,
    this.catatanAdmin,
    this.meja,
    this.bundling,
  });

  factory Reservasi.fromJson(Map<String, dynamic> json, {String? docId}) => Reservasi(
    idReservasi: docId ?? json['id_reservasi']?.toString() ?? '',
    kodeReservasi: json['kode_reservasi'] ?? '',
    tanggal: json['tanggal'] is String
        ? json['tanggal']
        : json['tanggal'].toString(),
    waktuMulai: json['waktu_mulai'] ?? '',
    waktuSelesai: json['waktu_selesai'] ?? '',
    jumlahOrang: json['jumlah_orang'] ?? 0,
    lokasiMeja: json['lokasi_meja'] ?? 'indoor',
    status: json['status'] ?? 'menunggu',
    request: json['request'],
    catatanAdmin: json['catatan_admin'],
    meja: json['meja'] != null ? Meja.fromJson(json['meja']) : null,
    bundling: json['bundling'] != null ? Bundling.fromJson(json['bundling']) : null,
  );

  bool get canCancel => status == 'menunggu';
  bool get canPay => status == 'menunggu';
}
