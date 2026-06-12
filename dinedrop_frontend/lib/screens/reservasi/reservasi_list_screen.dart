import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/reservasi_provider.dart';
import '../../providers/payment_provider.dart';
import '../../models/reservasi.dart';
import 'reservasi_screen.dart';

class ReservasiListScreen extends StatefulWidget {
  const ReservasiListScreen({super.key});
  @override
  State<ReservasiListScreen> createState() => _ReservasiListScreenState();
}

class _ReservasiListScreenState extends State<ReservasiListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<ReservasiProvider>().fetchAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ReservasiProvider>();

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: const Text('Reservasi Saya'),
        backgroundColor: AppTheme.bgDeep,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => context.read<ReservasiProvider>().fetchAll(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => const ReservasiScreen()),
        ).then((_) => context.read<ReservasiProvider>().fetchAll()),
        backgroundColor: AppTheme.maroon,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text('Buat Reservasi', style: AppTheme.buttonText.copyWith(fontSize: 13)),
      ),
      body: _buildBody(prov),
    );
  }

  Widget _buildBody(ReservasiProvider prov) {
    if (prov.isLoading) {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 4,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, __) => DineShimmer(width: double.infinity, height: 130, borderRadius: 16),
      );
    }

    if (prov.error != null) {
      return DineErrorState(
        message: prov.error!,
        onRetry: () => context.read<ReservasiProvider>().fetchAll(),
      );
    }

    if (prov.list.isEmpty) {
      return DineEmptyState(
        message: 'Belum ada reservasi',
        sub: 'Buat reservasi pertamamu sekarang',
        icon: Icons.event_note_outlined,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: prov.list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _ReservasiCard(
        reservasi: prov.list[i],
        onCancel: () => _confirmCancel(prov.list[i]),
        onPay: () => _goToPayment(prov.list[i]),
      ),
    );
  }

  void _confirmCancel(Reservasi r) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Batalkan Reservasi?'),
        content: Text(
          'Reservasi ${r.kodeReservasi} akan dibatalkan. Tindakan ini tidak dapat diurungkan.',
          style: AppTheme.bodyMuted,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Tidak', style: TextStyle(color: Colors.white60)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final ok = await context.read<ReservasiProvider>().cancel(r.idReservasi);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(ok ? 'Reservasi dibatalkan' : context.read<ReservasiProvider>().submitError ?? 'Gagal'),
                  backgroundColor: ok ? AppTheme.cardElevated : AppTheme.danger,
                ));
            },
            child: Text('Ya, Batalkan', style: TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
  }

  void _goToPayment(Reservasi r) {
    _showCreatePayment(r);
  }

  void _showCreatePayment(Reservasi r) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CreatePaymentSheet(reservasi: r),
    );
  }
}

// ─── Reservasi Card ───────────────────────────────────────────────────────────
class _ReservasiCard extends StatelessWidget {
  final Reservasi reservasi;
  final VoidCallback onCancel;
  final VoidCallback onPay;
  const _ReservasiCard({required this.reservasi, required this.onCancel, required this.onPay});

  @override
  Widget build(BuildContext context) {
    final r = reservasi;
    final df = DateFormat('EEE, d MMM yyyy', 'id_ID');
    DateTime? dt;
    try { dt = DateTime.parse(r.tanggal); } catch (_) {}

    return Container(
      decoration: AppTheme.cardDecoration(radius: 16),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.cardElevated,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.event_seat_rounded, color: AppTheme.rose, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.kodeReservasi,
                          style: AppTheme.body.copyWith(fontWeight: FontWeight.w700)),
                      Text(
                        dt != null ? df.format(dt) : r.tanggal,
                        style: AppTheme.caption,
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: r.status),
              ],
            ),
          ),

          Divider(height: 1, color: AppTheme.divider),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                _infoRow(Icons.schedule_rounded, '${r.waktuMulai} – ${r.waktuSelesai}'),
                const SizedBox(height: 6),
                _infoRow(Icons.people_rounded, '${r.jumlahOrang} orang'),
                const SizedBox(height: 6),
                _infoRow(Icons.location_on_rounded,
                    r.lokasiMeja == 'private_room' ? 'Private Room' : _capitalize(r.lokasiMeja)),
                if (r.meja != null) ...[
                  const SizedBox(height: 6),
                  _infoRow(Icons.table_restaurant_rounded, 'Meja ${r.meja!.nomorMeja}'),
                ],
                if (r.bundling != null) ...[
                  const SizedBox(height: 6),
                  _infoRow(Icons.local_offer_rounded, r.bundling!.namaPaket,
                      valueColor: AppTheme.gold),
                ],
                if (r.request != null && r.request!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  _infoRow(Icons.notes_rounded, r.request!, maxLines: 2),
                ],
              ],
            ),
          ),

          // Action buttons
          if (r.canCancel || r.canPay)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Row(
                children: [
                  if (r.canCancel)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onCancel,
                        icon: const Icon(Icons.cancel_outlined, size: 16),
                        label: const Text('Batalkan'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.danger,
                          side: BorderSide(color: AppTheme.danger.withOpacity(0.5)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                  if (r.canCancel && r.canPay) const SizedBox(width: 10),
                  if (r.canPay)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onPay,
                        icon: const Icon(Icons.payment_rounded, size: 16),
                        label: const Text('Bayar DP'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.maroon,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          minimumSize: Size.zero,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, {Color? valueColor, int maxLines = 1}) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 15, color: AppTheme.goldDim),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          text,
          style: AppTheme.caption.copyWith(color: valueColor ?? Colors.white70),
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );

  String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

// ─── Create Payment Sheet ─────────────────────────────────────────────────────
class _CreatePaymentSheet extends StatefulWidget {
  final Reservasi reservasi;
  const _CreatePaymentSheet({required this.reservasi});
  @override
  State<_CreatePaymentSheet> createState() => _CreatePaymentSheetState();
}

class _CreatePaymentSheetState extends State<_CreatePaymentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _totalCtrl = TextEditingController();
  final _dpCtrl = TextEditingController();
  final _catatanCtrl = TextEditingController();
  String _metode = 'transfer_bank';

  final _metodeOptions = const [
    ('transfer_bank', 'Transfer Bank'),
    ('virtual_account', 'Virtual Account'),
    ('e_wallet', 'E-Wallet'),
    ('qris', 'QRIS'),
    ('tunai', 'Tunai'),
  ];

  @override
  void dispose() {
    _totalCtrl.dispose();
    _dpCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<PaymentProvider>();

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4,
              decoration: BoxDecoration(color: AppTheme.divider, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Text('Buat Pembayaran DP', style: AppTheme.h3),
            Text('Reservasi: ${widget.reservasi.kodeReservasi}', style: AppTheme.caption),
            const SizedBox(height: 16),

            // Metode
            DropdownButtonFormField<String>(
              value: _metode,
              dropdownColor: AppTheme.cardElevated,
              decoration: AppTheme.inputDecoration('Metode Pembayaran', prefixIcon: Icons.payment_rounded),
              items: _metodeOptions.map((m) => DropdownMenuItem(value: m.$1, child: Text(m.$2))).toList(),
              onChanged: (v) => setState(() => _metode = v!),
            ),
            const SizedBox(height: 12),

            // Total tagihan
            TextFormField(
              controller: _totalCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: AppTheme.inputDecoration('Total Tagihan (Rp)', prefixIcon: Icons.receipt_long_rounded),
              validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 12),

            // Jumlah DP
            TextFormField(
              controller: _dpCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: AppTheme.inputDecoration('Jumlah DP (min. 30%)', prefixIcon: Icons.money_rounded),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Wajib diisi';
                final dp = double.tryParse(v);
                final total = double.tryParse(_totalCtrl.text);
                if (dp == null) return 'Angka tidak valid';
                if (total != null && dp < total * 0.3) return 'Minimum DP 30% dari total';
                return null;
              },
            ),
            const SizedBox(height: 12),

            // Catatan
            TextFormField(
              controller: _catatanCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: AppTheme.inputDecoration('Catatan (opsional)', prefixIcon: Icons.notes_rounded),
              maxLines: 2,
            ),
            const SizedBox(height: 20),

            DineButton(
              label: 'Konfirmasi Pembayaran',
              icon: Icons.check_circle_outline_rounded,
              isLoading: prov.isSubmitting,
              onTap: _submit,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final result = await context.read<PaymentProvider>().create(
      idReservasi: widget.reservasi.idReservasi,
      metodePembayaran: _metode,
      totalTagihan: double.parse(_totalCtrl.text),
      jumlahDp: double.parse(_dpCtrl.text),
      catatan: _catatanCtrl.text,
    );
    if (mounted) {
      Navigator.pop(context);
      if (result != null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Payment berhasil dibuat! Upload bukti di tab Payment.'),
        ));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.read<PaymentProvider>().submitError ?? 'Gagal'),
          backgroundColor: AppTheme.danger,
        ));
      }
    }
  }
}
