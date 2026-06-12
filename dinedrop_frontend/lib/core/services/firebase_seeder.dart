import 'package:cloud_firestore/cloud_firestore.dart';

/// Auto-seeds Firestore with default meja & bundling data
/// if the collections are empty. Saves manual setup time.
class FirebaseSeeder {
  static final _firestore = FirebaseFirestore.instance;

  static Future<void> seedIfEmpty() async {
    await _seedMeja();
    await _seedBundling();
  }

  static Future<void> _seedMeja() async {
    final snapshot = await _firestore.collection('meja').limit(1).get();
    if (snapshot.docs.isNotEmpty) return; // sudah ada data

    final mejaData = [
      {
        'nomor_meja': 1,
        'nama_meja': 'Meja Romantis',
        'kapasitas': '2',
        'lokasi': 'indoor',
        'status': 'available',
        'foto_meja': null,
        'deskripsi': 'Meja untuk 2 orang di area indoor',
        'is_active': true,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      },
      {
        'nomor_meja': 2,
        'nama_meja': 'Meja Keluarga A',
        'kapasitas': '4',
        'lokasi': 'indoor',
        'status': 'available',
        'foto_meja': null,
        'deskripsi': 'Meja keluarga kapasitas 4 orang',
        'is_active': true,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      },
      {
        'nomor_meja': 3,
        'nama_meja': 'Meja Taman',
        'kapasitas': '4',
        'lokasi': 'outdoor',
        'status': 'available',
        'foto_meja': null,
        'deskripsi': 'Meja outdoor dengan view taman',
        'is_active': true,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      },
      {
        'nomor_meja': 4,
        'nama_meja': 'Meja Keluarga B',
        'kapasitas': '6',
        'lokasi': 'indoor',
        'status': 'available',
        'foto_meja': null,
        'deskripsi': 'Meja besar kapasitas 6 orang',
        'is_active': true,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      },
      {
        'nomor_meja': 5,
        'nama_meja': 'Ruang VIP',
        'kapasitas': '8',
        'lokasi': 'private_room',
        'status': 'available',
        'foto_meja': null,
        'deskripsi': 'Ruangan privat untuk acara khusus',
        'is_active': true,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      },
      {
        'nomor_meja': 6,
        'nama_meja': 'Meja Rombongan',
        'kapasitas': '10',
        'lokasi': 'private_room',
        'status': 'available',
        'foto_meja': null,
        'deskripsi': 'Meja besar untuk rombongan',
        'is_active': true,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      },
    ];

    final batch = _firestore.batch();
    for (final data in mejaData) {
      batch.set(_firestore.collection('meja').doc(), data);
    }
    await batch.commit();
  }

  static Future<void> _seedBundling() async {
    final snapshot = await _firestore.collection('bundling').limit(1).get();
    if (snapshot.docs.isNotEmpty) return; // sudah ada data

    final bundlingData = [
      {
        'nama_paket': 'Paket Couple Dinner',
        'deskripsi': 'Dinner romantis untuk 2 orang. Termasuk 2 main course, 2 dessert, dan 2 minuman.',
        'foto_paket': null,
        'harga_normal': 350000,
        'harga_diskon': 280000,
        'persentase_diskon': 20.0,
        'min_orang': 2,
        'max_orang': 2,
        'stok': 10,
        'is_active': true,
        'berlaku_mulai': null,
        'berlaku_sampai': null,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      },
      {
        'nama_paket': 'Paket Family Feast',
        'deskripsi': 'Paket makan keluarga 4-6 orang. Termasuk 4 main course, nasi, sambal, dan es teh.',
        'foto_paket': null,
        'harga_normal': 600000,
        'harga_diskon': 480000,
        'persentase_diskon': 20.0,
        'min_orang': 4,
        'max_orang': 6,
        'stok': 8,
        'is_active': true,
        'berlaku_mulai': null,
        'berlaku_sampai': null,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      },
      {
        'nama_paket': 'Paket Premium VIP',
        'deskripsi': 'Paket premium untuk 6-10 orang. Menu spesial chef, free flow drinks, dan dessert platter.',
        'foto_paket': null,
        'harga_normal': 1500000,
        'harga_diskon': 1200000,
        'persentase_diskon': 20.0,
        'min_orang': 6,
        'max_orang': 10,
        'stok': 5,
        'is_active': true,
        'berlaku_mulai': null,
        'berlaku_sampai': null,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      },
    ];

    final batch = _firestore.batch();
    for (final data in bundlingData) {
      batch.set(_firestore.collection('bundling').doc(), data);
    }
    await batch.commit();
  }
}
