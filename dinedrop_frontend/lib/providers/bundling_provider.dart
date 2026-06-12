import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/bundling.dart';

class BundlingProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Bundling> _list = [];
  bool _isLoading = false;
  String? _error;

  List<Bundling> get list => _list;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetch({int? jumlahOrang}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('bundling')
          .where('is_active', isEqualTo: true)
          .get();

      List<Bundling> allBundling = snapshot.docs
          .map((doc) => Bundling.fromJson(
                doc.data(),
                docId: doc.id,
              ))
          .toList();

      // Filter client-side berdasarkan jumlah orang
      if (jumlahOrang != null) {
        allBundling = allBundling.where((b) {
          if (jumlahOrang < b.minOrang) return false;
          if (b.maxOrang != null && jumlahOrang > b.maxOrang!) return false;
          return true;
        }).toList();
      }

      _list = allBundling;
    } catch (e) {
      _error = 'Gagal mengambil data bundling. Coba lagi.';
    }

    _isLoading = false;
    notifyListeners();
  }
}
