import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/meja_provider.dart';
import '../../models/meja.dart';
import '../reservasi/reservasi_screen.dart';

class MejaScreen extends StatefulWidget {
  const MejaScreen({super.key});
  @override
  State<MejaScreen> createState() => _MejaScreenState();
}

class _MejaScreenState extends State<MejaScreen> {
  String? _filterLokasi;
  final _lokasiOptions = const ['indoor', 'outdoor', 'private_room'];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<MejaProvider>().fetchAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<MejaProvider>();

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: const Text('Daftar Meja'),
        backgroundColor: AppTheme.bgDeep,
        actions: [
          if (_filterLokasi != null)
            TextButton(
              onPressed: () { setState(() => _filterLokasi = null); context.read<MejaProvider>().fetchAll(); },
              child: Text('Reset', style: TextStyle(color: AppTheme.rose)),
            ),
        ],
      ),
      body: Column(
        children: [
          // Filter lokasi
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              children: _lokasiOptions.map((loc) {
                final selected = _filterLokasi == loc;
                final label = loc == 'private_room' ? 'Private Room' : _capitalize(loc);
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(label),
                    selected: selected,
                    onSelected: (_) {
                      setState(() => _filterLokasi = selected ? null : loc);
                      context.read<MejaProvider>().fetchAll(lokasi: selected ? null : loc);
                    },
                    selectedColor: AppTheme.maroon,
                    checkmarkColor: Colors.white,
                    backgroundColor: AppTheme.cardElevated,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : Colors.white60, fontSize: 12,
                    ),
                    side: BorderSide(color: selected ? AppTheme.maroon : AppTheme.divider),
                  ),
                );
              }).toList(),
            ),
          ),

          Expanded(child: _buildBody(prov)),
        ],
      ),
    );
  }

  Widget _buildBody(MejaProvider prov) {
    if (prov.isLoading) {
      return GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.85,
        ),
        itemCount: 6,
        itemBuilder: (_, __) => DineShimmer(width: double.infinity, height: 180, borderRadius: 16),
      );
    }

    if (prov.error != null) {
      return DineErrorState(message: prov.error!, onRetry: () => context.read<MejaProvider>().fetchAll());
    }

    if (prov.list.isEmpty) {
      return DineEmptyState(
        message: 'Tidak ada meja tersedia',
        sub: 'Coba ubah filter lokasi',
        icon: Icons.table_restaurant_outlined,
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.85,
      ),
      itemCount: prov.list.length,
      itemBuilder: (_, i) => _MejaCard(meja: prov.list[i]),
    );
  }

  String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class _MejaCard extends StatelessWidget {
  final Meja meja;
  const _MejaCard({required this.meja});

  @override
  Widget build(BuildContext context) {
    final isAvailable = meja.status == 'available';
    return GestureDetector(
      onTap: () {
        if (isAvailable) {
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => ReservasiScreen(mejaId: meja.idMeja),
          ));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Meja ${meja.nomorMeja} sedang ${meja.status}'),
            backgroundColor: AppTheme.cardElevated,
          ));
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: AppTheme.cardDecoration(radius: 16),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: isAvailable
                        ? AppTheme.maroon.withOpacity(0.2)
                        : AppTheme.cardElevated,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.table_restaurant_rounded,
                    color: isAvailable ? AppTheme.rose : Colors.white24,
                    size: 22,
                  ),
                ),
                Container(
                  width: 10, height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isAvailable ? AppTheme.success : AppTheme.danger,
                    boxShadow: [BoxShadow(
                      color: (isAvailable ? AppTheme.success : AppTheme.danger).withOpacity(0.5),
                      blurRadius: 6,
                    )],
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text('Meja ${meja.nomorMeja}',
                style: AppTheme.h3.copyWith(fontSize: 16)),
            if (meja.namaMeja != null) ...[
              const SizedBox(height: 2),
              Text(meja.namaMeja!, style: AppTheme.caption, maxLines: 1),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.people_rounded, size: 14, color: AppTheme.goldDim),
                const SizedBox(width: 4),
                Text('${meja.kapasitas} pax', style: AppTheme.caption.copyWith(color: AppTheme.gold)),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.location_on_rounded, size: 14, color: AppTheme.goldDim),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    meja.lokasi == 'private_room' ? 'Private Room' : _capitalize(meja.lokasi),
                    style: AppTheme.caption.copyWith(color: AppTheme.gold),
                    maxLines: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: isAvailable
                    ? AppTheme.maroon.withOpacity(0.15)
                    : AppTheme.cardElevated,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  isAvailable ? 'Pesan Sekarang' : _capitalize(meja.status),
                  style: AppTheme.caption.copyWith(
                    color: isAvailable ? AppTheme.rose : Colors.white38,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
