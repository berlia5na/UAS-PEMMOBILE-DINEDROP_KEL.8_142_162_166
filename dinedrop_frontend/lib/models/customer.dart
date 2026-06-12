class Customer {
  final String uid; // Firebase Auth UID
  final String nama;
  final String email;
  final String? noHp;
  final String? gender;
  final String? tanggalLahir;
  final String status;

  Customer({
    required this.uid,
    required this.nama,
    required this.email,
    this.noHp,
    this.gender,
    this.tanggalLahir,
    required this.status,
  });

  factory Customer.fromJson(Map<String, dynamic> json, {String? uid}) => Customer(
    uid: uid ?? json['uid'] ?? '',
    nama: json['nama'] ?? '',
    email: json['email'] ?? '',
    noHp: json['no_hp'],
    gender: json['gender'],
    tanggalLahir: json['tanggal_lahir'],
    status: json['status'] ?? 'aktif',
  );

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'nama': nama,
    'email': email,
    'no_hp': noHp,
    'gender': gender,
    'tanggal_lahir': tanggalLahir,
    'status': status,
  };
}
