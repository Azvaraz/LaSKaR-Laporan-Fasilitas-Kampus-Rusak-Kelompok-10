import 'package:flutter/material.dart';

import '../theme/laskar_theme.dart';

/// Membatasi lebar tampilan maksimal 420px saat dibuka di Edge/Web
class MobileFrame extends StatelessWidget {
  const MobileFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFECEEF0),
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Container(
          decoration: const BoxDecoration(
            color: LaskarColors.surface,
            border: Border.symmetric(
              vertical: BorderSide(color: LaskarColors.outlineSubtle),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class LaskarLogo extends StatelessWidget {
  const LaskarLogo({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: LaskarColors.primary,
        borderRadius: BorderRadius.circular(size > 32 ? 12 : 6),
      ),
      child: Icon(
        Icons.grid_view_rounded,
        color: LaskarColors.onPrimary,
        size: size * 0.52,
      ),
    );
  }
}

class LaskarCard extends StatelessWidget {
  const LaskarCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: LaskarColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LaskarColors.outlineSubtle),
      ),
      child: child,
    );
  }
}

class LaskarInfoRow extends StatelessWidget {
  const LaskarInfoRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: LaskarColors.onSurfaceMuted,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: LaskarColors.onSurfaceCard,
            ),
          ),
        ),
      ],
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    late final Color bg;
    late final Color fg;
    late final Color border;
    late final String label;

    switch (status) {
      case 'ditangani':
        bg = LaskarColors.charcoalMid;
        fg = LaskarColors.onPrimary;
        border = LaskarColors.charcoalMid;
        label = 'Ditangani';
        break;
      case 'selesai':
        bg = LaskarColors.primary;
        fg = LaskarColors.onPrimary;
        border = LaskarColors.primary;
        label = 'Selesai';
        break;
      default:
        bg = LaskarColors.surfaceMuted;
        fg = LaskarColors.onSurface;
        border = LaskarColors.outlineSubtle;
        label = 'Dilaporkan';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

String formatTanggalIndo(DateTime dt) {
  final local = dt.toLocal();
  const bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];
  final jam = local.hour.toString().padLeft(2, '0');
  final menit = local.minute.toString().padLeft(2, '0');
  return '${local.day} ${bulan[local.month - 1]} ${local.year}, $jam:$menit';
}

void showLaskarToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontSize: 13)),
        backgroundColor: LaskarColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
}