import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/reservasi_provider.dart';
import '../../providers/meja_provider.dart';
import '../../providers/bundling_provider.dart';
import '../../models/meja.dart';
import '../../models/bundling.dart';

class ReservasiScreen extends StatefulWidget {
  final String? mejaId;
  final String? bundlingId;
  const ReservasiScreen({super.key, this.mejaId, this.bundlingId});

  @override
  State<ReservasiScreen> createState() => _ReservasiScreenState();
}

class _ReservasiScreenState extends State<ReservasiScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _jumlahOrangCtrl = TextEditingController(text: '2');
  final _requestCtrl = TextEditingController();

  // Form state
  DateTime? _tanggal;
  TimeOfDay? _waktuMulai;
  TimeOfDay? _waktuSelesai;
  String _lokasiMeja = 'indoor';
  Meja? _selectedMeja;
  Bundling? _selectedBundling;
  bool _mejaSudahDicari = false;

  final _df = DateFormat('yyyy-MM-dd');
  final _dfDisplay = DateFormat('EEE, d MMMM yyyy', 'id_ID');
  final rupiah = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      if (!mounted) return;
      await context.read<BundlingProvider>().fetch();
      if (!mounted) return;
      if (widget.bundlingId != null) {
        final bundlingProv = context.read<BundlingProvider>();
        final found = bundlingProv.list.where((b) => b.idBundle == widget.bundlingId).toList();
        if (found.isNotEmpty) {
          setState(() => _selectedBundling = found.first);
        }
      }
    });
    if (widget.mejaId != null) {
      _loadPreselectedMeja();
    }
  }

  void _loadPreselectedMeja() {
    final mejaList = context.read<MejaProvider>().list;
    if (mejaList.isNotEmpty) {
      final found = mejaList.where((m) => m.idMeja == widget.mejaId).toList();
      if (found.isNotEmpty) setState(() => _selectedMeja = found.first);
    }
  }

  @override
  void dispose() {
    _jumlahOrangCtrl.dispose();
    _requestCtrl.dispose();
    super.dispose();
  }

  String _formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (_, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(primary: AppTheme.maroon),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() { _tanggal = picked; _mejaSudahDicari = false; });
      context.read<MejaProvider>().clearTersedia();
    }
  }

  Future<void> _pickWaktuMulai() async {
    final t = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 12, minute: 0),
      builder: (_, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(primary: AppTheme.maroon),
        ),
        child: child!,
      ),
    );
    if (t != null) {
      setState(() { _waktuMulai = t; _mejaSudahDicari = false; });
      context.read<MejaProvider>().clearTersedia();
    }
  }

  Future<void> _pickWaktuSelesai() async {
    final t = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 14, minute: 0),
      builder: (_, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(primary: AppTheme.maroon),
        ),
        child: child!,
      ),
    );
    if (t != null) {
      setState(() { _waktuSelesai = t; _mejaSudahDicari = false; });
      context.read<MejaProvider>().clearTersedia();
    }
  }

  Future<void> _cariMeja() async {
    if (_tanggal == null) { _showSnack('Pilih tanggal terlebih dahulu'); return; }
    if (_waktuMulai == null) { _showSnack('Pilih waktu mulai'); return; }
    if (_waktuSelesai == null) { _showSnack('Pilih waktu selesai'); return; }
    final jumlah = int.tryParse(_jumlahOrangCtrl.text);
    if (jumlah == null || jumlah < 1) { _showSnack('Jumlah orang tidak valid'); return; }

    final mejaProv = context.read<MejaProvider>();
    await mejaProv.fetchTersedia(
      tanggal: _df.format(_tanggal!),
      waktuMulai: _formatTime(_waktuMulai!),
      waktuSelesai: _formatTime(_waktuSelesai!),
      jumlahOrang: jumlah,
    );
    if (mounted) setState(() { _mejaSudahDicari = true; _selectedMeja = null; });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_tanggal == null) { _showSnack('Pilih tanggal'); return; }
    if (_waktuMulai == null) { _showSnack('Pilih waktu mulai'); return; }
    if (_waktuSelesai == null) { _showSnack('Pilih waktu selesai'); return; }
    if (_selectedMeja == null) { _showSnack('Pilih meja terlebih dahulu'); return; }

    final reservasiProv = context.read<ReservasiProvider>();
    final result = await reservasiProv.create({
      'id_meja': _selectedMeja!.idMeja,
      if (_selectedBundling != null) 'id_bundle': _selectedBundling!.idBundle,
      'tanggal': _df.format(_tanggal!),
      'waktu_mulai': _formatTime(_waktuMulai!),
      'waktu_selesai': _formatTime(_waktuSelesai!),
      'jumlah_orang': int.parse(_jumlahOrangCtrl.text),
      'lokasi_meja': _lokasiMeja,
      if (_requestCtrl.text.isNotEmpty) 'request': _requestCtrl.text,
    });

    if (!mounted) return;
    if (result != null) {
      _showSuccessDialog(result.kodeReservasi);
    } else {
      _showSnack(reservasiProv.submitError ?? 'Gagal membuat reservasi', isError: true);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? AppTheme.danger : AppTheme.cardElevated,
    ));
  }

  void _showSuccessDialog(String kode) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Row(children: [
          Icon(Icons.check_circle_rounded, color: AppTheme.success),
          const SizedBox(width: 10),
          const Text('Reservasi Berhasil!'),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Kode reservasi kamu:', style: AppTheme.bodyMuted),
            const SizedBox(height: 8),
            Text(kode, style: AppTheme.h2.copyWith(color: AppTheme.rose, letterSpacing: 2)),
            const SizedBox(height: 12),
            Text('Segera selesaikan pembayaran DP untuk konfirmasi.', style: AppTheme.caption, textAlign: TextAlign.center),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () { Navigator.pop(context); Navigator.pop(context); },
            child: Text('Selesai', style: TextStyle(color: AppTheme.rose)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mejaProv = context.watch<MejaProvider>();
    final reservasiProv = context.watch<ReservasiProvider>();
    final bundlingProv = context.watch<BundlingProvider>();

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(title: const Text('Buat Reservasi'), backgroundColor: AppTheme.bgDeep),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Tanggal ────────────────────────────────────────────
              Text('Tanggal & Waktu', style: AppTheme.label),
              const SizedBox(height: 10),
              _PickerTile(
                icon: Icons.calendar_today_rounded,
                label: _tanggal != null ? _dfDisplay.format(_tanggal!) : 'Pilih Tanggal',
                onTap: _pickDate,
                hasValue: _tanggal != null,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _PickerTile(
                      icon: Icons.access_time_rounded,
                      label: _waktuMulai != null ? _formatTime(_waktuMulai!) : 'Mulai',
                      onTap: _pickWaktuMulai,
                      hasValue: _waktuMulai != null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _PickerTile(
                      icon: Icons.access_time_filled_rounded,
                      label: _waktuSelesai != null ? _formatTime(_waktuSelesai!) : 'Selesai',
                      onTap: _pickWaktuSelesai,
                      hasValue: _waktuSelesai != null,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              Text('Detail Tamu', style: AppTheme.label),
              const SizedBox(height: 10),

              // ── Jumlah orang ────────────────────────────────────────
              TextFormField(
                controller: _jumlahOrangCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: AppTheme.inputDecoration('Jumlah Orang', prefixIcon: Icons.people_rounded),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Wajib diisi';
                  final n = int.tryParse(v);
                  if (n == null || n < 1 || n > 50) return 'Jumlah 1–50 orang';
                  return null;
                },
              ),
              const SizedBox(height: 10),

              // ── Lokasi meja ─────────────────────────────────────────
              DropdownButtonFormField<String>(
                value: _lokasiMeja,
                dropdownColor: AppTheme.cardElevated,
                decoration: AppTheme.inputDecoration('Preferensi Lokasi', prefixIcon: Icons.location_on_rounded),
                style: const TextStyle(color: Colors.white),
                items: const [
                  DropdownMenuItem(value: 'indoor', child: Text('Indoor')),
                  DropdownMenuItem(value: 'outdoor', child: Text('Outdoor')),
                  DropdownMenuItem(value: 'private_room', child: Text('Private Room')),
                ],
                onChanged: (v) => setState(() => _lokasiMeja = v!),
              ),
              const SizedBox(height: 20),

              // ── Cari Meja ───────────────────────────────────────────
              DineButton(
                label: 'Cari Meja Tersedia',
                icon: Icons.search_rounded,
                isLoading: mejaProv.isSearching,
                onTap: _cariMeja,
              ),

              // Hasil meja tersedia
              if (_mejaSudahDicari) ...[
                const SizedBox(height: 16),
                if (mejaProv.tersedia.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: AppTheme.cardDecoration(),
                    child: Row(children: [
                      Icon(Icons.search_off_rounded, color: AppTheme.goldDim),
                      const SizedBox(width: 10),
                      Expanded(child: Text(
                        'Tidak ada meja tersedia pada waktu ini. Coba tanggal/waktu lain.',
                        style: AppTheme.caption,
                      )),
                    ]),
                  )
                else ...[
                  Text('Pilih Meja', style: AppTheme.label),
                  const SizedBox(height: 8),
                  ...mejaProv.tersedia.map((m) => _buildMejaCard(m)),
                ],
              ] else if (_selectedMeja != null) ...[
                const SizedBox(height: 16),
                Text('Meja Pilihan Anda', style: AppTheme.label),
                const SizedBox(height: 8),
                _buildMejaCard(_selectedMeja!),
                const SizedBox(height: 8),
                Text(
                  'Atau klik "Cari Meja Tersedia" untuk melihat opsi meja lain.',
                  style: AppTheme.caption.copyWith(color: AppTheme.goldDim),
                ),
              ],

              const SizedBox(height: 20),
              Text('Paket Bundling (Opsional)', style: AppTheme.label),
              const SizedBox(height: 8),

              // ── Bundling dropdown ───────────────────────────────────
              if (bundlingProv.isLoading)
                DineShimmer(width: double.infinity, height: 50, borderRadius: 12)
              else
                DropdownButtonFormField<Bundling?>(
                  value: _selectedBundling,
                  dropdownColor: AppTheme.cardElevated,
                  decoration: AppTheme.inputDecoration('Pilih Paket (opsional)', prefixIcon: Icons.local_offer_rounded),
                  style: const TextStyle(color: Colors.white),
                  isExpanded: true,
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Tidak menggunakan paket')),
                    ...bundlingProv.list.map((b) => DropdownMenuItem(
                      value: b,
                      child: Text('${b.namaPaket} – ${rupiah.format(b.hargaDiskon)}',
                          overflow: TextOverflow.ellipsis),
                    )),
                  ],
                  onChanged: (v) => setState(() => _selectedBundling = v),
                ),

              const SizedBox(height: 16),

              // ── Request khusus ──────────────────────────────────────
              TextFormField(
                controller: _requestCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: AppTheme.inputDecoration(
                  'Permintaan khusus (opsional)',
                  prefixIcon: Icons.notes_rounded,
                ),
                maxLines: 3,
                maxLength: 500,
                buildCounter: (_, {required currentLength, required isFocused, maxLength}) => Text(
                  '$currentLength/$maxLength',
                  style: AppTheme.caption,
                ),
              ),

              const SizedBox(height: 24),

              DineButton(
                label: 'Buat Reservasi',
                icon: Icons.event_seat_rounded,
                isLoading: reservasiProv.isSubmitting,
                onTap: _submit,
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMejaCard(Meja m) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () => setState(() => _selectedMeja = m),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: _selectedMeja?.idMeja == m.idMeja
                ? AppTheme.primaryGradient
                : AppTheme.cardGradient,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _selectedMeja?.idMeja == m.idMeja
                  ? AppTheme.maroon
                  : AppTheme.divider,
            ),
          ),
          child: Row(children: [
            Icon(Icons.table_restaurant_rounded,
                color: _selectedMeja?.idMeja == m.idMeja ? Colors.white : AppTheme.rose),
            const SizedBox(width: 10),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Meja ${m.nomorMeja}${m.namaMeja != null ? ' – ${m.namaMeja}' : ''}',
                    style: AppTheme.body.copyWith(fontWeight: FontWeight.w600)),
                Text('Kapasitas: ${m.kapasitas} • ${m.lokasi}', style: AppTheme.caption),
              ],
            )),
            if (_selectedMeja?.idMeja == m.idMeja)
              const Icon(Icons.check_circle_rounded, color: Colors.white),
          ]),
        ),
      ),
    );
  }
}

// ─── Helper widget ────────────────────────────────────────────────────────────
class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool hasValue;
  const _PickerTile({required this.icon, required this.label, required this.onTap, required this.hasValue});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.cardElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasValue ? AppTheme.maroon.withOpacity(0.5) : Colors.transparent,
        ),
      ),
      child: Row(children: [
        Icon(icon, size: 18, color: hasValue ? AppTheme.rose : Colors.white38),
        const SizedBox(width: 10),
        Expanded(child: Text(
          label,
          style: AppTheme.body.copyWith(color: hasValue ? Colors.white : Colors.white38),
          overflow: TextOverflow.ellipsis,
        )),
        Icon(Icons.arrow_drop_down_rounded, color: Colors.white38),
      ]),
    ),
  );
}
