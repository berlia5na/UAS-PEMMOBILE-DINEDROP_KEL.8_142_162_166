import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ─── Color Palette ───────────────────────────────────────────────────────
  static const Color bgDeep       = Color(0xFF0D0505);
  static const Color bgDark       = Color(0xFF1A0A0A);
  static const Color cardBg       = Color(0xFF2D1010);
  static const Color cardElevated = Color(0xFF3D1515);
  static const Color maroon       = Color(0xFF8B1A1A);
  static const Color maroonLight  = Color(0xFFB22222);
  static const Color maroonGlow   = Color(0xFFD44444);
  static const Color rose         = Color(0xFFE88080);
  static const Color gold         = Color(0xFFC4A882);
  static const Color goldDim      = Color(0xFF8A7260);
  static const Color success      = Color(0xFF4CAF50);
  static const Color warning      = Color(0xFFFFC107);
  static const Color danger       = Color(0xFFE74C3C);
  static const Color divider      = Color(0xFF3D1515);
  static const Color shimBase     = Color(0xFF2D1010);
  static const Color shimHigh     = Color(0xFF4A1A1A);

  // ─── Gradients ────────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [maroon, maroonLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient bgGradient = LinearGradient(
    colors: [bgDeep, bgDark],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [cardBg, cardElevated],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFC4A882), Color(0xFFE8CFA0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ─── Status Colors ────────────────────────────────────────────────────────
  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'menunggu':      return warning;
      case 'dikonfirmasi':  return const Color(0xFF2196F3);
      case 'selesai':       return success;
      case 'dibatalkan':    return danger;
      case 'no_show':       return Colors.grey;
      case 'dp_dibayar':    return const Color(0xFF2196F3);
      case 'lunas':         return success;
      case 'gagal':         return danger;
      case 'refund':        return Colors.purple;
      default:              return Colors.grey;
    }
  }

  static String statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'menunggu':      return 'Menunggu';
      case 'dikonfirmasi':  return 'Dikonfirmasi';
      case 'selesai':       return 'Selesai';
      case 'dibatalkan':    return 'Dibatalkan';
      case 'no_show':       return 'No Show';
      case 'dp_dibayar':    return 'DP Dibayar';
      case 'lunas':         return 'Lunas';
      case 'gagal':         return 'Gagal';
      case 'refund':        return 'Refund';
      default:              return status;
    }
  }

  // ─── BoxDecoration helpers ────────────────────────────────────────────────
  static BoxDecoration cardDecoration({double radius = 16}) => BoxDecoration(
    gradient: cardGradient,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: divider, width: 0.5),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.3),
        blurRadius: 8,
        offset: const Offset(0, 4),
      ),
    ],
  );

  static BoxDecoration primaryCardDecoration({double radius = 16}) => BoxDecoration(
    gradient: primaryGradient,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: [
      BoxShadow(
        color: maroon.withOpacity(0.4),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ],
  );

  // ─── Text Styles ──────────────────────────────────────────────────────────
  static TextStyle get h1 => GoogleFonts.poppins(
    fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 0.5,
  );
  static TextStyle get h2 => GoogleFonts.poppins(
    fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white,
  );
  static TextStyle get h3 => GoogleFonts.poppins(
    fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white,
  );
  static TextStyle get body => GoogleFonts.poppins(
    fontSize: 14, color: Colors.white,
  );
  static TextStyle get bodyMuted => GoogleFonts.poppins(
    fontSize: 14, color: Colors.white60,
  );
  static TextStyle get caption => GoogleFonts.poppins(
    fontSize: 12, color: Colors.white54,
  );
  static TextStyle get label => GoogleFonts.poppins(
    fontSize: 13, fontWeight: FontWeight.w500, color: gold,
  );
  static TextStyle get buttonText => GoogleFonts.poppins(
    fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white, letterSpacing: 1,
  );

  // ─── Input Decoration helper ──────────────────────────────────────────────
  static InputDecoration inputDecoration(String hint, {IconData? prefixIcon, Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white38),
      filled: true,
      fillColor: cardElevated,
      prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: Colors.white38, size: 20) : null,
      suffixIcon: suffix,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: maroon, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: danger, width: 2),
      ),
      errorStyle: const TextStyle(color: rose),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  // ─── ThemeData ────────────────────────────────────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgDark,
      colorScheme: const ColorScheme.dark(
        primary: maroon,
        onPrimary: Colors.white,
        secondary: rose,
        onSecondary: Colors.white,
        surface: cardBg,
        onSurface: Colors.white,
        error: danger,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: bgDeep,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 18, fontWeight: FontWeight.w600,
          color: Colors.white, letterSpacing: 1,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: bgDeep,
        selectedItemColor: maroon,
        unselectedItemColor: Colors.white38,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedLabelStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontSize: 10),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardElevated,
        hintStyle: const TextStyle(color: Colors.white38),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: maroon, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: danger, width: 2),
        ),
        errorStyle: const TextStyle(color: rose),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: maroon,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 1),
          elevation: 4,
          shadowColor: maroon.withOpacity(0.4),
        ),
      ),
      dividerTheme: const DividerThemeData(color: divider, thickness: 1),
      dialogTheme: DialogThemeData(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: cardElevated,
        contentTextStyle: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

// ─── Reusable Widgets ─────────────────────────────────────────────────────────

/// Shimmer loading widget — dipakai untuk skeleton loading state
class DineShimmer extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;
  const DineShimmer({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });
  @override
  State<DineShimmer> createState() => _DineShimmerState();
}

class _DineShimmerState extends State<DineShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1400),
    )..repeat();
    _anim = Tween<double>(begin: -2, end: 2).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _anim,
    builder: (_, __) => Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        gradient: LinearGradient(
          begin: Alignment(_anim.value - 1, 0),
          end: Alignment(_anim.value, 0),
          colors: const [
            AppTheme.shimBase, AppTheme.shimHigh, AppTheme.shimBase,
          ],
        ),
      ),
    ),
  );
}

/// Badge status reservasi / payment
class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge({super.key, required this.status});
  @override
  Widget build(BuildContext context) {
    final color = AppTheme.statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5), width: 1),
      ),
      child: Text(
        AppTheme.statusLabel(status),
        style: GoogleFonts.poppins(
          fontSize: 11, fontWeight: FontWeight.w600, color: color,
        ),
      ),
    );
  }
}

/// Tombol primary gradient
class DineButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isLoading;
  final IconData? icon;
  final double height;

  const DineButton({
    super.key,
    required this.label,
    this.onTap,
    this.isLoading = false,
    this.icon,
    this.height = 50,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: height,
        decoration: BoxDecoration(
          gradient: onTap != null
              ? AppTheme.primaryGradient
              : const LinearGradient(colors: [Color(0xFF4A1A1A), Color(0xFF4A1A1A)]),
          borderRadius: BorderRadius.circular(12),
          boxShadow: onTap != null
              ? [BoxShadow(color: AppTheme.maroon.withOpacity(0.35), blurRadius: 10, offset: const Offset(0, 4))]
              : [],
        ),
        child: Center(
          child: isLoading
              ? const SizedBox(
                  width: 22, height: 22,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                    ],
                    Text(label, style: AppTheme.buttonText),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Empty state widget
class DineEmptyState extends StatelessWidget {
  final String message;
  final String? sub;
  final IconData icon;
  final VoidCallback? onRetry;
  const DineEmptyState({
    super.key,
    required this.message,
    this.sub,
    this.icon = Icons.inbox_outlined,
    this.onRetry,
  });
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: AppTheme.cardElevated),
          const SizedBox(height: 16),
          Text(message, style: AppTheme.h3, textAlign: TextAlign.center),
          if (sub != null) ...[
            const SizedBox(height: 8),
            Text(sub!, style: AppTheme.bodyMuted, textAlign: TextAlign.center),
          ],
          if (onRetry != null) ...[
            const SizedBox(height: 24),
            SizedBox(
              width: 140,
              child: DineButton(label: 'Coba Lagi', onTap: onRetry, height: 44),
            ),
          ],
        ],
      ),
    ),
  );
}

/// Error state widget
class DineErrorState extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const DineErrorState({super.key, required this.message, this.onRetry});
  @override
  Widget build(BuildContext context) => DineEmptyState(
    message: 'Terjadi Kesalahan',
    sub: message,
    icon: Icons.wifi_off_rounded,
    onRetry: onRetry,
  );
}
