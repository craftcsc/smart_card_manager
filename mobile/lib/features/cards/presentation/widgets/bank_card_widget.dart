import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/security/pan_masker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/smart_card.dart';

class BankCardWidget extends StatefulWidget {
  const BankCardWidget({
    super.key,
    required this.card,
    required this.isPanRevealed,
    required this.onToggleReveal,
  });

  final SmartCard card;
  final bool isPanRevealed;
  final VoidCallback onToggleReveal;

  @override
  State<BankCardWidget> createState() => _BankCardWidgetState();
}

class _BankCardWidgetState extends State<BankCardWidget> {
  Timer? _cvvTimer;
  int _remainingSeconds = 0;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant BankCardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.card.dynamicCvv != widget.card.dynamicCvv) {
      _syncTimer();
    }
  }

  void _syncTimer() {
    _cvvTimer?.cancel();
    final cvv = widget.card.dynamicCvv;
    if (cvv == null || cvv.isExpired()) {
      _remainingSeconds = 0;
      return;
    }
    _remainingSeconds = cvv.remainingSeconds();
    _cvvTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final left = cvv.remainingSeconds();
      setState(() => _remainingSeconds = left);
      if (left <= 0) {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _cvvTimer?.cancel();
    super.dispose();
  }

  Color _parseCardColor(String hex) {
    try {
      return Color(int.parse(hex));
    } catch (_) {
      return AppTheme.navyPrimary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final card = widget.card;
    final baseColor = _parseCardColor(card.themeColorHex);
    final activeCvv =
        card.dynamicCvv != null && _remainingSeconds > 0 ? card.dynamicCvv : null;

    final displayedPan = widget.isPanRevealed
        ? PanMasker.formatPartialReveal(
            binFirst6: card.panBin,
            last4: card.panLast4,
          )
        : card.maskedPan;

    return RepaintBoundary(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: card.isFrozen
                ? [const Color(0xFF3E4C59), const Color(0xFF1F2933)]
                : [baseColor, baseColor.withValues(alpha: 0.78)],
          ),
          boxShadow: [
            BoxShadow(
              color: baseColor.withValues(alpha: 0.28),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        card.alias,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${card.type.name.toUpperCase()} · ${card.network.name.toUpperCase()}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.74),
                          fontSize: 11,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: card.isFrozen
                        ? AppTheme.dangerRed.withValues(alpha: 0.9)
                        : AppTheme.tealAccent.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        card.isFrozen
                            ? Icons.ac_unit_rounded
                            : Icons.verified_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        card.isFrozen
                            ? l10n.cardFrozenBadge
                            : l10n.cardActiveBadge,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    displayedPan,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2.0,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: widget.isPanRevealed ? l10n.hidePan : l10n.revealPan,
                  onPressed: widget.onToggleReveal,
                  icon: Icon(
                    widget.isPanRevealed
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.holderName,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'EXP ${card.formattedExpiry}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                if (activeCvv != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.goldAccent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'CVV ${activeCvv.code}',
                          style: const TextStyle(
                            color: AppTheme.navyPrimary,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          l10n.cvvExpiresIn(_remainingSeconds),
                          style: const TextStyle(
                            color: AppTheme.navyPrimary,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Divider(color: Colors.white.withValues(alpha: 0.16), height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _CardBalancePill(
                  label: l10n.currentBalanceLabel,
                  value: CurrencyFormatter.format(
                    card.currentBalance,
                    currency: card.currency,
                  ),
                ),
                _CardBalancePill(
                  label: l10n.availableCreditLabel,
                  value: CurrencyFormatter.format(
                    card.availableCredit,
                    currency: card.currency,
                  ),
                  alignEnd: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CardBalancePill extends StatelessWidget {
  const _CardBalancePill({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.72),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}
