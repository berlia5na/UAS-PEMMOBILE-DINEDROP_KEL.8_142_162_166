import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/bundling_provider.dart';
import '../../models/bundling.dart';
import '../reservasi/reservasi_screen.dart';

class BundlingScreen extends StatefulWidget {
  const BundlingScreen({super.key});
  @override
  State<BundlingScreen> createState() => _BundlingScreenState();
}

class _BundlingScreenState extends State<BundlingScreen> {
  final rupiah = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  int? _filterOrang;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<BundlingProvider>().fetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<BundlingProvider>();

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: const Text('Paket Bundling'),
        backgroundColor: AppTheme.bgDeep,
        actions: [
          if (_filterOrang != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton(
                onPressed: () { setState(() => _filterOrang = null); context.read<BundlingProvider>().fetch(); },
                child: Text('Reset', style: TextStyle(color: AppTheme.rose)),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips jumlah orang
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              children: [2, 4, 6, 8, 10, 15, 20].map((n) {
                final selected = _filterOrang == n;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text('$n orang'),
                    selected: selected,
                    onSelected: (_) {
                      setState(() => _filterOrang = selected ? null : n);
                      context.read<BundlingProvider>().fetch(jumlahOrang: selected ? null : n);
                    },
                    selectedColor: AppTheme.maroon,
                    checkmarkColor: Colors.white,
                    backgroundColor: AppTheme.cardElevated,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : Colors.white60,
                      fontSize: 12,
                    ),
                    side: BorderSide(
                      color: selected ? AppTheme.maroon : AppTheme.divider,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Content
          Expanded(
            child: _buildBody(prov),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BundlingProvider prov) {
    if (prov.isLoading) {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 4,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, __) => DineShimmer(width: double.infinity, height: 160, borderRadius: 16),
      );
    }

    if (prov.error != null) {
      return DineErrorState(message: prov.error!, onRetry: () => context.read<BundlingProvider>().fetch());
    }

    if (prov.list.isEmpty) {
      return DineEmptyState(
        message: 'Tidak ada paket tersedia',
        sub: _filterOrang != null ? 'Coba filter jumlah orang lain' : 'Paket bundling belum tersedia saat ini',
        icon: Icons.local_offer_outlined,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: prov.list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _BundlingCard(
        bundling: prov.list[i],
        rupiah: rupiah,
        onPilih: () => _showDetail(prov.list[i]),
      ),
    );
  }

  void _showDetail(Bundling b) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _BundlingDetail(bundling: b, rupiah: rupiah),
    );
  }
}

class _BundlingCard extends StatelessWidget {
  final Bundling bundling;
  final NumberFormat rupiah;
  final VoidCallback onPilih;
  const _BundlingCard({required this.bundling, required this.rupiah, required this.onPilih});

  @override
  Widget build(BuildContext context) {
    final b = bundling;
    final pct = b.persentaseDiskon;

    return GestureDetector(
      onTap: onPilih,
      child: Container(
        decoration: AppTheme.cardDecoration(radius: 16),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(b.namaPaket,
                          style: AppTheme.h3.copyWith(fontSize: 16), maxLines: 2),
                      const SizedBox(height: 4),
                      if (b.deskripsi != null)
                        Text(b.deskripsi!, style: AppTheme.bodyMuted, maxLines: 3),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                if (pct != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '-${pct.toStringAsFixed(0)}%',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(color: AppTheme.divider, height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.people_rounded, color: AppTheme.goldDim, size: 16),
                const SizedBox(width: 4),
                Text(
                  '${b.minOrang}${b.maxOrang != null ? '–${b.maxOrang}' : '+'} orang',
                  style: AppTheme.caption.copyWith(color: AppTheme.gold),
                ),
                const SizedBox(width: 16),
                Icon(Icons.inventory_2_rounded, color: AppTheme.goldDim, size: 16),
                const SizedBox(width: 4),
                Text('Stok: ${b.stok}', style: AppTheme.caption.copyWith(color: AppTheme.gold)),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      rupiah.format(b.hargaNormal),
                      style: AppTheme.caption.copyWith(
                          decoration: TextDecoration.lineThrough, color: Colors.white38),
                    ),
                    Text(
                      rupiah.format(b.hargaDiskon),
                      style: AppTheme.body.copyWith(
                          color: AppTheme.rose, fontWeight: FontWeight.w800, fontSize: 18),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BundlingDetail extends StatelessWidget {
  final Bundling bundling;
  final NumberFormat rupiah;
  const _BundlingDetail({required this.bundling, required this.rupiah});

  @override
  Widget build(BuildContext context) {
    final b = bundling;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(width: 40, height: 4,
              decoration: BoxDecoration(color: AppTheme.divider, borderRadius: BorderRadius.circular(2))),
          ),
          const SizedBox(height: 20),
          Text(b.namaPaket, style: AppTheme.h2),
          const SizedBox(height: 8),
          if (b.deskripsi != null) Text(b.deskripsi!, style: AppTheme.bodyMuted),
          const SizedBox(height: 20),
          _row('Untuk', '${b.minOrang}${b.maxOrang != null ? '–${b.maxOrang}' : '+'} orang'),
          _row('Stok', '${b.stok} tersedia'),
          _row('Harga Normal', rupiah.format(b.hargaNormal)),
          _row('Harga Diskon', rupiah.format(b.hargaDiskon), valueColor: AppTheme.rose),
          if (b.persentaseDiskon != null)
            _row('Diskon', '${b.persentaseDiskon!.toStringAsFixed(0)}%', valueColor: AppTheme.success),
          const SizedBox(height: 24),
          DineButton(
            label: 'Gunakan Paket Ini',
            icon: Icons.event_seat_rounded,
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => ReservasiScreen(bundlingId: b.idBundle),
              ));
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {Color? valueColor}) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Text('$label ', style: AppTheme.bodyMuted),
        const Spacer(),
        Text(value, style: AppTheme.body.copyWith(
          fontWeight: FontWeight.w600, color: valueColor ?? Colors.white,
        )),
      ],
    ),
  );
}
