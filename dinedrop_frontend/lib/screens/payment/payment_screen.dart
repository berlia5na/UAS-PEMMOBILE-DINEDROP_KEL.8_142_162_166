import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/payment_provider.dart';
import '../../models/payment.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final rupiah = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<PaymentProvider>().fetchAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<PaymentProvider>();

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: const Text('Pembayaran'),
        backgroundColor: AppTheme.bgDeep,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => context.read<PaymentProvider>().fetchAll(),
          ),
        ],
      ),
      body: _buildBody(prov),
    );
  }

  Widget _buildBody(PaymentProvider prov) {
    if (prov.isLoading) {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 3,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, __) => DineShimmer(width: double.infinity, height: 180, borderRadius: 16),
      );
    }

    if (prov.error != null) {
      return DineErrorState(
        message: prov.error!,
        onRetry: () => context.read<PaymentProvider>().fetchAll(),
      );
    }

    if (prov.list.isEmpty) {
      return DineEmptyState(
        message: 'Belum ada pembayaran',
        sub: 'Buat reservasi dan bayar DP untuk konfirmasi meja',
        icon: Icons.receipt_long_outlined,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: prov.list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _PaymentCard(
        payment: prov.list[i],
        rupiah: rupiah,
        onUpload: () => _pickAndUpload(prov.list[i].idPayment),
      ),
    );
  }

  Future<void> _pickAndUpload(String idPayment) async {
    final picker = ImagePicker();
    final img = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1200,
    );
    if (img == null || !mounted) return;

    final payProv = context.read<PaymentProvider>();
    final ok = await payProv.uploadBukti(idPayment, img);
    if (!context.mounted) return;

    final errMsg = payProv.submitError ?? 'Gagal upload';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok
          ? '✓ Bukti berhasil diupload! Menunggu konfirmasi admin.'
          : errMsg),
      backgroundColor: ok ? AppTheme.cardElevated : AppTheme.danger,
    ));
  }
}

// ─── Payment Card ─────────────────────────────────────────────────────────────
class _PaymentCard extends StatelessWidget {
  final Payment payment;
  final NumberFormat rupiah;
  final VoidCallback onUpload;
  const _PaymentCard({required this.payment, required this.rupiah, required this.onUpload});

  @override
  Widget build(BuildContext context) {
    final p = payment;
    final batas = p.batasPembayaran != null
        ? DateFormat('d MMM yyyy, HH:mm').format(DateTime.parse(p.batasPembayaran!))
        : null;

    return Container(
      decoration: AppTheme.cardDecoration(radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: p.isMenunggu ? AppTheme.primaryGradient : AppTheme.cardGradient,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Icon(
                  p.isLunas
                      ? Icons.check_circle_rounded
                      : p.isDpDibayar
                          ? Icons.pending_rounded
                          : Icons.payment_rounded,
                  color: Colors.white,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.kodePembayaran,
                          style: AppTheme.body.copyWith(fontWeight: FontWeight.w700)),
                      Text(p.metodePembayaran.replaceAll('_', ' ').toUpperCase(),
                          style: AppTheme.caption.copyWith(letterSpacing: 1)),
                    ],
                  ),
                ),
                StatusBadge(status: p.statusPembayaran),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ringkasan biaya
                _rowInfo('Total Tagihan', rupiah.format(p.totalTagihan)),
                _rowInfo('Jumlah DP', rupiah.format(p.jumlahDp), valueColor: AppTheme.rose),
                _rowInfo('Sisa Tagihan', rupiah.format(p.sisaTagihan)),
                if (batas != null)
                  _rowInfo('Batas Bayar', batas, valueColor: AppTheme.warning),

                // Progress bar DP
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: p.totalTagihan > 0 ? (p.totalTagihan - p.sisaTagihan) / p.totalTagihan : 0,
                    backgroundColor: AppTheme.cardElevated,
                    valueColor: AlwaysStoppedAnimation(
                      p.isLunas ? AppTheme.success : AppTheme.rose,
                    ),
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  p.isLunas
                      ? 'Sudah lunas'
                      : 'DP ${((p.jumlahDp / p.totalTagihan) * 100).toStringAsFixed(0)}% terbayar',
                  style: AppTheme.caption.copyWith(color: AppTheme.goldDim),
                ),

                // Catatan
                if (p.catatan != null && p.catatan!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.cardElevated,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(children: [
                      Icon(Icons.notes_rounded, size: 14, color: AppTheme.goldDim),
                      const SizedBox(width: 8),
                      Expanded(child: Text(p.catatan!, style: AppTheme.caption)),
                    ]),
                  ),
                ],

                // Upload bukti (jika masih menunggu)
                if (p.isMenunggu) ...[
                  const SizedBox(height: 14),
                  DineButton(
                    label: 'Upload Bukti Pembayaran',
                    icon: Icons.upload_rounded,
                    onTap: onUpload,
                    height: 44,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Upload bukti transfer untuk konfirmasi reservasi',
                    style: AppTheme.caption.copyWith(color: Colors.white38),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rowInfo(String label, String value, {Color? valueColor}) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        Text(label, style: AppTheme.bodyMuted),
        const Spacer(),
        Text(value, style: AppTheme.body.copyWith(
          fontWeight: FontWeight.w600, color: valueColor ?? Colors.white,
        )),
      ],
    ),
  );
}
