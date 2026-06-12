import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/meja.dart';

class MejaProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Meja> _list = [];
  List<Meja> _tersedia = [];
  bool _isLoading = false;
  bool _isSearching = false;
  String? _error;

  List<Meja> get list => _list;
  List<Meja> get tersedia => _tersedia;
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  String? get error => _error;

  Future<void> fetchAll({String? lokasi}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      Query query = _firestore
          .collection('meja')
          .where('is_active', isEqualTo: true);

      if (lokasi != null) {
        query = query.where('lokasi', isEqualTo: lokasi);
      }

      final snapshot = await query.get();
      _list = snapshot.docs
          .map((doc) => Meja.fromJson(
                doc.data() as Map<String, dynamic>,
                docId: doc.id,
              ))
          .toList();
      
      // Sort in-memory by nomorMeja ascending
      _list.sort((a, b) => a.nomorMeja.compareTo(b.nomorMeja));
    } catch (e) {
      _error = 'Gagal mengambil data meja. Coba lagi.';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Cek meja tersedia berdasarkan tanggal, waktu, dan jumlah orang.
  /// Logika:
  /// 1. Ambil semua meja aktif
  /// 2. Ambil semua reservasi pada tanggal tersebut (non-cancelled)
  /// 3. Filter meja yang tidak bentrok waktu
  /// 4. Filter meja yang kapasitasnya cukup
  Future<void> fetchTersedia({
    required String tanggal,
    required String waktuMulai,
    required String waktuSelesai,
    required int jumlahOrang,
  }) async {
    _isSearching = true;
    _tersedia = [];
    _error = null;
    notifyListeners();

    try {
      // 1. Ambil semua meja aktif
      final mejaSnapshot = await _firestore
          .collection('meja')
          .where('is_active', isEqualTo: true)
          .get();

      final semuaMeja = mejaSnapshot.docs
          .map((doc) => Meja.fromJson(
                doc.data(),
                docId: doc.id,
              ))
          .toList();

      // 2. Ambil reservasi di tanggal tersebut yang masih aktif
      final reservasiSnapshot = await _firestore
          .collection('reservasi')
          .where('tanggal', isEqualTo: tanggal)
          .get();

      // 3. Cari ID meja yang bentrok
      final Set<String> mejaTerpesan = {};

      for (final doc in reservasiSnapshot.docs) {
        final data = doc.data();
        final status = data['status'] ?? '';
        if (status == 'dibatalkan' || status == 'no_show') {
          continue;
        }
        final rWaktuMulai = data['waktu_mulai'] ?? '';
        final rWaktuSelesai = data['waktu_selesai'] ?? '';
        final rIdMeja = data['id_meja']?.toString() ?? '';

        // Cek overlap waktu:
        // Ada bentrok jika: rWaktuMulai < waktuSelesai DAN rWaktuSelesai > waktuMulai
        if (rWaktuMulai.compareTo(waktuSelesai) < 0 &&
            rWaktuSelesai.compareTo(waktuMulai) > 0) {
          mejaTerpesan.add(rIdMeja);
        }
      }

      // 4. Filter meja: tidak terpesan DAN kapasitas cukup
      _tersedia = semuaMeja.where((meja) {
        if (mejaTerpesan.contains(meja.idMeja)) return false;
        final kapasitas = int.tryParse(meja.kapasitas) ?? 0;
        return kapasitas >= jumlahOrang;
      }).toList();
    } catch (e) {
      _error = 'Gagal mencari meja tersedia. Coba lagi.';
    }

    _isSearching = false;
    notifyListeners();
  }

  void clearTersedia() {
    _tersedia = [];
    notifyListeners();
  }
}
