import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/reservasi.dart';
import '../models/meja.dart';
import '../models/bundling.dart';

class ReservasiProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<Reservasi> _list = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _error;
  String? _submitError;

  List<Reservasi> get list => _list;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get error => _error;
  String? get submitError => _submitError;

  String get _uid => _auth.currentUser!.uid;

  Future<void> fetchAll() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('reservasi')
          .where('id_pengguna', isEqualTo: _uid)
          .get();

      _list = snapshot.docs
          .map((doc) => Reservasi.fromJson(
                doc.data(),
                docId: doc.id,
              ))
          .toList();

      // Sort in-memory by tanggal descending, and waktuMulai descending
      _list.sort((a, b) {
        int comp = b.tanggal.compareTo(a.tanggal);
        if (comp != 0) return comp;
        return b.waktuMulai.compareTo(a.waktuMulai);
      });
    } catch (e) {
      _error = 'Gagal mengambil data reservasi. Coba lagi.';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Buat reservasi baru. Return Reservasi jika sukses, null jika gagal.
  Future<Reservasi?> create(Map<String, dynamic> data) async {
    _isSubmitting = true;
    _submitError = null;
    notifyListeners();

    try {
      final idMeja = data['id_meja']?.toString() ?? '';
      final tanggal = data['tanggal'];
      final waktuMulai = data['waktu_mulai'];
      final waktuSelesai = data['waktu_selesai'];

      // Cek apakah meja bentrok
      final reservasiExist = await _firestore
          .collection('reservasi')
          .where('id_meja', isEqualTo: idMeja)
          .where('tanggal', isEqualTo: tanggal)
          .get();

      for (final doc in reservasiExist.docs) {
        final rData = doc.data();
        final status = rData['status'] ?? '';
        if (status == 'dibatalkan' || status == 'no_show') {
          continue;
        }
        final rMulai = rData['waktu_mulai'] ?? '';
        final rSelesai = rData['waktu_selesai'] ?? '';

        // Cek overlap waktu
        if (rMulai.compareTo(waktuSelesai) < 0 &&
            rSelesai.compareTo(waktuMulai) > 0) {
          _submitError = 'Meja sudah dipesan pada waktu tersebut. Pilih meja atau waktu lain.';
          _isSubmitting = false;
          notifyListeners();
          return null;
        }
      }

      // Generate kode reservasi unik
      final kode = 'DD-${_generateRandomCode(8)}';

      // Ambil snapshot meja untuk disimpan bersama reservasi
      Map<String, dynamic>? mejaSnapshot;
      final mejaDoc = await _firestore.collection('meja').doc(idMeja).get();
      if (mejaDoc.exists) {
        mejaSnapshot = mejaDoc.data();
        mejaSnapshot?['id_meja'] = mejaDoc.id;
      }

      // Ambil snapshot bundling jika ada
      Map<String, dynamic>? bundlingSnapshot;
      if (data['id_bundle'] != null) {
        final bundlingDoc = await _firestore
            .collection('bundling')
            .doc(data['id_bundle'].toString())
            .get();
        if (bundlingDoc.exists) {
          bundlingSnapshot = bundlingDoc.data();
          bundlingSnapshot?['id_bundle'] = bundlingDoc.id;
        }
      }

      // Simpan ke Firestore
      final reservasiData = {
        'id_pengguna': _uid,
        'id_meja': idMeja,
        'id_bundle': data['id_bundle']?.toString(),
        'tanggal': tanggal,
        'waktu_mulai': waktuMulai,
        'waktu_selesai': waktuSelesai,
        'jumlah_orang': data['jumlah_orang'],
        'lokasi_meja': data['lokasi_meja'] ?? 'indoor',
        'request': data['request'],
        'status': 'menunggu',
        'kode_reservasi': kode,
        'meja': mejaSnapshot,
        'bundling': bundlingSnapshot,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      };

      final docRef = await _firestore.collection('reservasi').add(reservasiData);

      final created = Reservasi(
        idReservasi: docRef.id,
        kodeReservasi: kode,
        tanggal: tanggal,
        waktuMulai: waktuMulai,
        waktuSelesai: waktuSelesai,
        jumlahOrang: data['jumlah_orang'],
        lokasiMeja: data['lokasi_meja'] ?? 'indoor',
        status: 'menunggu',
        request: data['request'],
        meja: mejaSnapshot != null ? Meja.fromJson(mejaSnapshot) : null,
        bundling: bundlingSnapshot != null ? Bundling.fromJson(bundlingSnapshot) : null,
      );

      _list.insert(0, created);
      _isSubmitting = false;
      notifyListeners();
      return created;
    } catch (e) {
      _submitError = 'Gagal membuat reservasi. Coba lagi.';
      _isSubmitting = false;
      notifyListeners();
      return null;
    }
  }

  /// Batalkan reservasi
  Future<bool> cancel(String idReservasi) async {
    try {
      await _firestore.collection('reservasi').doc(idReservasi).update({
        'status': 'dibatalkan',
        'updated_at': FieldValue.serverTimestamp(),
      });

      // Update status lokal
      final idx = _list.indexWhere((r) => r.idReservasi == idReservasi);
      if (idx != -1) {
        final old = _list[idx];
        _list[idx] = Reservasi(
          idReservasi: old.idReservasi,
          kodeReservasi: old.kodeReservasi,
          tanggal: old.tanggal,
          waktuMulai: old.waktuMulai,
          waktuSelesai: old.waktuSelesai,
          jumlahOrang: old.jumlahOrang,
          lokasiMeja: old.lokasiMeja,
          status: 'dibatalkan',
          request: old.request,
          meja: old.meja,
          bundling: old.bundling,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      _submitError = 'Gagal membatalkan reservasi. Coba lagi.';
      notifyListeners();
      return false;
    }
  }

  void clearSubmitError() {
    _submitError = null;
    notifyListeners();
  }

  /// Generate random alphanumeric code
  String _generateRandomCode(int length) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return List.generate(length, (_) => chars[random.nextInt(chars.length)]).join();
  }
}
