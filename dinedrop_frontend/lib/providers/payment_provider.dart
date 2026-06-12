import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../models/payment.dart';

class PaymentProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  List<Payment> _list = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _error;
  String? _submitError;

  List<Payment> get list => _list;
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
      // Ambil semua payment milik customer ini
      final snapshot = await _firestore
          .collection('payments')
          .where('id_pengguna', isEqualTo: _uid)
          .get();

      final docs = List<QueryDocumentSnapshot>.from(snapshot.docs);
      docs.sort((a, b) {
        final aTime = (a.data() as Map<String, dynamic>)['created_at'] as Timestamp?;
        final bTime = (b.data() as Map<String, dynamic>)['created_at'] as Timestamp?;
        if (aTime == null && bTime == null) return 0;
        if (aTime == null) return 1;
        if (bTime == null) return -1;
        return bTime.compareTo(aTime); // descending
      });

      _list = docs
          .map((doc) => Payment.fromJson(
                doc.data() as Map<String, dynamic>,
                docId: doc.id,
              ))
          .toList();
    } catch (e) {
      _error = 'Gagal mengambil data pembayaran. Coba lagi.';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Buat payment (DP) untuk reservasi
  Future<Payment?> create({
    required String idReservasi,
    required String metodePembayaran,
    required double totalTagihan,
    required double jumlahDp,
    String? catatan,
  }) async {
    _isSubmitting = true;
    _submitError = null;
    notifyListeners();

    try {
      // Validasi DP minimal 30%
      final minDp = totalTagihan * 0.3;
      if (jumlahDp < minDp) {
        _submitError = 'Minimum DP adalah 30% dari total tagihan (Rp ${minDp.toStringAsFixed(0)})';
        _isSubmitting = false;
        notifyListeners();
        return null;
      }

      // Cek apakah sudah ada payment untuk reservasi ini
      final existingPayment = await _firestore
          .collection('payments')
          .where('id_reservasi', isEqualTo: idReservasi)
          .get();

      final activePayments = existingPayment.docs.where((doc) {
        final status = doc.data()['status_pembayaran']?.toString() ?? '';
        return status != 'gagal' && status != 'refund';
      });

      if (activePayments.isNotEmpty) {
        _submitError = 'Payment untuk reservasi ini sudah ada.';
        _isSubmitting = false;
        notifyListeners();
        return null;
      }

      // Generate kode pembayaran unik
      final kodePembayaran = 'PAY-${_generateRandomCode(10)}';

      // Batas pembayaran 24 jam dari sekarang
      final batasPembayaran = DateTime.now().add(const Duration(hours: 24));

      final paymentData = {
        'id_reservasi': idReservasi,
        'id_pengguna': _uid,
        'kode_pembayaran': kodePembayaran,
        'jumlah_dp': jumlahDp,
        'total_tagihan': totalTagihan,
        'sisa_tagihan': totalTagihan - jumlahDp,
        'metode_pembayaran': metodePembayaran,
        'status_pembayaran': 'menunggu',
        'bukti_pembayaran': null,
        'catatan': catatan,
        'tanggal_pembayaran': null,
        'batas_pembayaran': batasPembayaran.toIso8601String(),
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      };

      final docRef = await _firestore.collection('payments').add(paymentData);

      final payment = Payment(
        idPayment: docRef.id,
        idReservasi: idReservasi,
        kodePembayaran: kodePembayaran,
        jumlahDp: jumlahDp,
        totalTagihan: totalTagihan,
        sisaTagihan: totalTagihan - jumlahDp,
        metodePembayaran: metodePembayaran,
        statusPembayaran: 'menunggu',
        catatan: catatan,
        batasPembayaran: batasPembayaran.toIso8601String(),
      );

      _list.insert(0, payment);
      _isSubmitting = false;
      notifyListeners();
      return payment;
    } catch (e) {
      _submitError = 'Gagal membuat payment. Coba lagi.';
      _isSubmitting = false;
      notifyListeners();
      return null;
    }
  }

  /// Upload bukti pembayaran ke Firebase Storage
  Future<bool> uploadBukti(String idPayment, XFile imageFile) async {
    _isSubmitting = true;
    _submitError = null;
    notifyListeners();

    try {
      // Upload gambar ke Firebase Storage
      final ref = _storage.ref().child('bukti_pembayaran/$idPayment.jpg');
      await ref.putFile(File(imageFile.path));
      final downloadUrl = await ref.getDownloadURL();

      // Update payment di Firestore
      await _firestore.collection('payments').doc(idPayment).update({
        'bukti_pembayaran': downloadUrl,
        'status_pembayaran': 'dp_dibayar',
        'tanggal_pembayaran': DateTime.now().toIso8601String(),
        'updated_at': FieldValue.serverTimestamp(),
      });

      // Update status reservasi menjadi dikonfirmasi
      final paymentDoc = await _firestore.collection('payments').doc(idPayment).get();
      if (paymentDoc.exists) {
        final idReservasi = paymentDoc.data()?['id_reservasi'];
        if (idReservasi != null) {
          await _firestore.collection('reservasi').doc(idReservasi).update({
            'status': 'dikonfirmasi',
            'updated_at': FieldValue.serverTimestamp(),
          });
        }
      }

      // Update list lokal
      final idx = _list.indexWhere((p) => p.idPayment == idPayment);
      if (idx != -1) {
        final old = _list[idx];
        _list[idx] = Payment(
          idPayment: old.idPayment,
          idReservasi: old.idReservasi,
          kodePembayaran: old.kodePembayaran,
          jumlahDp: old.jumlahDp,
          totalTagihan: old.totalTagihan,
          sisaTagihan: old.sisaTagihan,
          metodePembayaran: old.metodePembayaran,
          statusPembayaran: 'dp_dibayar',
          buktiPembayaran: downloadUrl,
          catatan: old.catatan,
          tanggalPembayaran: DateTime.now().toIso8601String(),
          batasPembayaran: old.batasPembayaran,
        );
      }

      _isSubmitting = false;
      notifyListeners();
      return true;
    } catch (e) {
      _submitError = 'Gagal upload bukti pembayaran. Coba lagi.';
      _isSubmitting = false;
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
