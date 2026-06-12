import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Customer? _customer;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;

  Customer? get customer => _customer;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _customer != null;

  // Panggil saat app dibuka — restore sesi dari Firebase Auth
  Future<void> loadUser() async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = _auth.currentUser;
      if (user != null) {
        // Ambil data customer dari Firestore
        final doc = await _firestore
            .collection('customers')
            .doc(user.uid)
            .get();

        if (doc.exists) {
          _customer = Customer.fromJson(doc.data()!, uid: user.uid);
        } else {
          // Dokumen tidak ditemukan, sign out
          await _auth.signOut();
          _customer = null;
        }
      }
    } catch (e) {
      // Error → sign out, balik ke login
      await _auth.signOut();
      _customer = null;
    }

    _isLoading = false;
    _isInitialized = true;
    notifyListeners();
  }

  // Login — Firebase Auth email/password
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;
      if (user == null) throw Exception('Login gagal');

      // Ambil data customer dari Firestore
      final doc = await _firestore
          .collection('customers')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        _customer = Customer.fromJson(doc.data()!, uid: user.uid);
      } else {
        // Buat dokumen customer baru jika belum ada
        final customerData = {
          'nama': user.displayName ?? email.split('@').first,
          'email': email,
          'no_hp': null,
          'gender': null,
          'tanggal_lahir': null,
          'status': 'aktif',
          'created_at': FieldValue.serverTimestamp(),
          'updated_at': FieldValue.serverTimestamp(),
        };
        await _firestore.collection('customers').doc(user.uid).set(customerData);
        _customer = Customer.fromJson(customerData, uid: user.uid);
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _errorMessage = _parseFirebaseError(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Terjadi kesalahan. Coba lagi.';
      notifyListeners();
      return false;
    }
  }

  // Register — Firebase Auth + simpan profil ke Firestore
  Future<bool> register(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: data['email'],
        password: data['password'],
      );

      final user = credential.user;
      if (user == null) throw Exception('Register gagal');

      // Update display name di Firebase Auth
      await user.updateDisplayName(data['nama']);

      // Simpan profil customer ke Firestore
      final customerData = {
        'nama': data['nama'],
        'email': data['email'],
        'no_hp': data['no_hp'],
        'gender': data['gender'],
        'tanggal_lahir': data['tanggal_lahir'],
        'status': 'aktif',
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      };

      await _firestore.collection('customers').doc(user.uid).set(customerData);

      _customer = Customer.fromJson(customerData, uid: user.uid);
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      _errorMessage = _parseFirebaseError(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Terjadi kesalahan. Coba lagi.';
      notifyListeners();
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (_) {}

    _customer = null;
    notifyListeners();
  }

  // Helper: translate Firebase Auth error codes ke bahasa Indonesia
  String _parseFirebaseError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Akun tidak ditemukan.';
      case 'wrong-password':
        return 'Password salah.';
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar.';
      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter).';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      case 'user-disabled':
        return 'Akun dinonaktifkan. Hubungi admin.';
      case 'network-request-failed':
        return 'Tidak dapat terhubung. Periksa koneksi internet.';
      default:
        return 'Terjadi kesalahan ($code). Coba lagi.';
    }
  }
}
