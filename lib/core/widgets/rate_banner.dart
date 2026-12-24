import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/account_providers.dart';
import '../theme/app_colors.dart';

class RateBanner extends ConsumerWidget {
  const RateBanner({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final api = ref.watch(apiProvider);
    if (api == null) return const SizedBox.shrink();
    final rl = api.rateLimiter;
    if (!rl.isLow && !rl.isCritical) return const SizedBox.shrink();
    final remaining = rl.remaining ?? 0;
    final until = rl.untilReset;
    final color = rl.isExhausted || rl.isCritical ? AppColors.danger : AppColors.warning;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      color: color.withValues(alpha: 0.15),
      child: Row(children: [
        Icon(Icons.speed, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(child: Text(
          rl.isExhausted
            ? 'API rate limit exhausted. Wait ${_fmt(until)}.'
            : 'API rate limit low: $remaining remaining${until != null ? ' · reset in ${_fmt(until)}' : ''}',
          style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600),
        )),
      ]),
    );
  }
  String _fmt(Duration? d) {
    if (d == null) return '?';
    if (d.isNegative) return 'now';
    final m = d.inMinutes;
    if (m < 60) return '${m}m';
    return '${d.inHours}h ${d.inMinutes % 60}m';
  }
}
