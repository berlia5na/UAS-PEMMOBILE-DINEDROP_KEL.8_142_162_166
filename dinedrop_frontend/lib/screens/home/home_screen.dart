import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/bundling_provider.dart';
import '../../providers/reservasi_provider.dart';
import '../bundling/bundling_screen.dart';
import '../meja/meja_screen.dart';
import '../reservasi/reservasi_list_screen.dart';
import '../payment/payment_screen.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _tabs = const [
    _HomeTab(),
    MejaScreen(),
    ReservasiListScreen(),
    PaymentScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: IndexedStack(index: _currentIndex, children: _tabs),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.bgDeep,
          border: Border(top: BorderSide(color: AppTheme.divider, width: 0.5)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, -4)),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.table_restaurant_rounded), label: 'Meja'),
            BottomNavigationBarItem(icon: Icon(Icons.event_note_rounded), label: 'Reservasi'),
            BottomNavigationBarItem(icon: Icon(Icons.payment_rounded), label: 'Payment'),
            BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profil'),
          ],
        ),
      ),
    );
  }
}

// ─── Home Tab ─────────────────────────────────────────────────────────────────
class _HomeTab extends StatefulWidget {
  const _HomeTab();
  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      if (!mounted) return;
      await context.read<BundlingProvider>().fetch();
      await Future.delayed(const Duration(milliseconds: 300));
      if (!mounted) return;
      await context.read<ReservasiProvider>().fetchAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final bundling = context.watch<BundlingProvider>();
    final reservasi = context.watch<ReservasiProvider>();
    final rupiah = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    // Reservasi mendatang (belum selesai/dibatalkan)
    final upcoming = reservasi.list
        .where((r) => !['selesai', 'dibatalkan', 'no_show'].contains(r.status))
        .take(3)
        .toList();

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: CustomScrollView(
        slivers: [
          // ── App Bar ──────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: AppTheme.bgDeep,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF2D0808), AppTheme.bgDeep],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppTheme.primaryGradient,
                          ),
                          child: const Icon(Icons.restaurant, color: Colors.white, size: 22),
                        ),
                        const Spacer(),
                        Text('DINEDROP',
                          style: AppTheme.label.copyWith(fontSize: 14, letterSpacing: 3)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Halo, ${auth.customer?.nama.split(' ').first ?? 'Tamu'} 👋',
                      style: AppTheme.h2,
                    ),
                    Text('Pesan meja favoritmu sekarang',
                        style: AppTheme.bodyMuted),
                  ],
                ),
              ),
            ),
            title: Text('DINEDROP', style: AppTheme.label.copyWith(letterSpacing: 2)),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Quick Actions ───────────────────────────────────
                  Row(
                    children: [
                      _QuickAction(
                        icon: Icons.add_circle_outline_rounded,
                        label: 'Buat\nReservasi',
                        onTap: () => _navigate(context, 2),
                      ),
                      const SizedBox(width: 10),
                      _QuickAction(
                        icon: Icons.table_restaurant_rounded,
                        label: 'Lihat\nMeja',
                        onTap: () => _navigate(context, 1),
                      ),
                      const SizedBox(width: 10),
                      _QuickAction(
                        icon: Icons.local_offer_rounded,
                        label: 'Paket\nBundling',
                        onTap: () => _navigate(context, 1),
                        isGold: true,
                      ),
                      const SizedBox(width: 10),
                      _QuickAction(
                        icon: Icons.receipt_long_rounded,
                        label: 'Riwayat\nPayment',
                        onTap: () => _navigate(context, 3),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // ── Upcoming Reservations ───────────────────────────
                  Row(
                    children: [
                      Text('Reservasi Mendatang', style: AppTheme.h3),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => _navigate(context, 2),
                        child: Text('Lihat Semua', style: AppTheme.caption.copyWith(color: AppTheme.rose)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (reservasi.isLoading)
                    ...List.generate(2, (_) => _ShimmerCard())
                  else if (reservasi.error != null)
                    DineErrorState(message: reservasi.error!, onRetry: () => context.read<ReservasiProvider>().fetchAll())
                  else if (upcoming.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: AppTheme.cardDecoration(),
                      child: Row(
                        children: [
                          Icon(Icons.event_available_rounded, color: AppTheme.goldDim, size: 32),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Belum ada reservasi', style: AppTheme.body.copyWith(fontWeight: FontWeight.w600)),
                                Text('Pesan meja sekarang untuk pengalaman terbaik', style: AppTheme.caption),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...upcoming.map((r) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: AppTheme.cardDecoration(),
                        child: Row(
                          children: [
                            Container(
                              width: 46, height: 46,
                              decoration: BoxDecoration(
                                color: AppTheme.cardElevated,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(Icons.calendar_today_rounded,
                                  color: AppTheme.rose, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(r.kodeReservasi,
                                      style: AppTheme.body.copyWith(fontWeight: FontWeight.w600)),
                                  Text(
                                    '${r.tanggal} • ${r.waktuMulai} – ${r.waktuSelesai}',
                                    style: AppTheme.caption,
                                  ),
                                  Text(
                                    '${r.jumlahOrang} orang • ${r.lokasiMeja}',
                                    style: AppTheme.caption.copyWith(color: AppTheme.goldDim),
                                  ),
                                ],
                              ),
                            ),
                            StatusBadge(status: r.status),
                          ],
                        ),
                      ),
                    )),

                  const SizedBox(height: 28),

                  // ── Featured Bundling ──────────────────────────────
                  Row(
                    children: [
                      Text('Paket Spesial', style: AppTheme.h3),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          gradient: AppTheme.goldGradient,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('PROMO', style: AppTheme.caption.copyWith(
                          color: AppTheme.bgDeep, fontWeight: FontWeight.w800, fontSize: 10,
                        )),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (bundling.isLoading)
                    SizedBox(
                      height: 180,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: 3,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (_, __) => _ShimmerCard(width: 200, height: 180),
                      ),
                    )
                  else if (bundling.error != null)
                    DineErrorState(message: bundling.error!, onRetry: () => context.read<BundlingProvider>().fetch())
                  else if (bundling.list.isEmpty)
                    DineEmptyState(message: 'Belum ada paket', icon: Icons.local_offer_outlined)
                  else
                    SizedBox(
                      height: 190,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: bundling.list.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (_, i) {
                          final b = bundling.list[i];
                          return GestureDetector(
                            onTap: () => _navigateToBundling(context),
                            child: Container(
                              width: 200,
                              decoration: AppTheme.cardDecoration(radius: 16),
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppTheme.maroon.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      '${b.minOrang}${b.maxOrang != null ? '–${b.maxOrang}' : '+'} orang',
                                      style: AppTheme.caption.copyWith(color: AppTheme.rose),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(b.namaPaket,
                                      style: AppTheme.body.copyWith(fontWeight: FontWeight.w700),
                                      maxLines: 2, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 6),
                                  if (b.deskripsi != null)
                                    Text(b.deskripsi!,
                                        style: AppTheme.caption,
                                        maxLines: 2, overflow: TextOverflow.ellipsis),
                                  const Spacer(),
                                  Text(
                                    rupiah.format(b.hargaNormal),
                                    style: AppTheme.caption.copyWith(
                                      decoration: TextDecoration.lineThrough,
                                      color: Colors.white38,
                                    ),
                                  ),
                                  Text(
                                    rupiah.format(b.hargaDiskon),
                                    style: AppTheme.body.copyWith(
                                      color: AppTheme.rose,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _navigate(BuildContext ctx, int index) {
    final state = ctx.findAncestorStateOfType<_HomeScreenState>();
    state?.setState(() => state._currentIndex = index);
  }

  void _navigateToBundling(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const BundlingScreen()));
  }
}

// ─── Quick Action Button ──────────────────────────────────────────────────────
class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isGold;
  const _QuickAction({required this.icon, required this.label, required this.onTap, this.isGold = false});

  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: isGold ? AppTheme.goldGradient : AppTheme.cardGradient,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isGold ? AppTheme.gold.withOpacity(0.3) : AppTheme.divider,
            width: 0.5,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isGold ? AppTheme.bgDeep : AppTheme.rose, size: 24),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTheme.caption.copyWith(
                color: isGold ? AppTheme.bgDeep : Colors.white70,
                fontWeight: FontWeight.w600,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// ─── Shimmer Card placeholder ─────────────────────────────────────────────────
class _ShimmerCard extends StatelessWidget {
  final double? width;
  final double height;
  const _ShimmerCard({this.width, this.height = 80});

  @override
  Widget build(BuildContext context) => DineShimmer(
    width: width ?? double.infinity,
    height: height,
    borderRadius: 14,
  );
}
