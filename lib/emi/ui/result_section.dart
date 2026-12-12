import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app_theme.dart';
import '../../core/format.dart';
import '../cubit/emi_cubit.dart';
import '../domain/models.dart';
import 'common.dart';
import 'illustrations.dart';

/// The monthly EMI (the most important number), then where the money goes.
class ResultSection extends StatelessWidget {
  const ResultSection({super.key, this.onInsightTap});

  /// Called when the "Interest is X% of your loan" line is tapped.
  final VoidCallback? onInsightTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EmiCubit, EmiState>(
      buildWhen: (previous, current) => previous.result != current.result,
      builder: (context, state) {
        final result = state.result;
        final input = state.input;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _EmiCard(result: result, input: input),
            if (result != null) ...[
              const SizedBox(height: 16),
              _BreakdownCard(result: result, onInsightTap: onInsightTap),
            ],
          ],
        );
      },
    );
  }
}

class _EmiCard extends StatelessWidget {
  const _EmiCard({required this.result, required this.input});

  final EmiResult? result;
  final LoanInput? input;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final result = this.result;
    final input = this.input;
    const onCard = Colors.white;
    final muted = onCard.withValues(alpha: 0.8);
    final isValid = result != null && input != null;

    final emiText = isValid ? formatInr(result.emi) : '₹ —';
    final subtitle = isValid
        ? 'for ${formatTenure(input.tenureMonths)} at '
              '${trimDecimals(input.annualRate)}% p.a.'
        : 'Fix the highlighted fields to see your EMI';

    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _EmiBadge(),
        const SizedBox(height: 12),
        Semantics(
          label: isValid ? 'Your monthly EMI is $emiText' : null,
          excludeSemantics: isValid,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              emiText,
              style: theme.textTheme.displayMedium?.copyWith(
                color: onCard,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: theme.textTheme.bodyLarge?.copyWith(color: muted),
        ),
      ],
    );

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: isValid ? 1 : 0.6,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primaryLight, AppColors.primaryDark],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: CustomPaint(
            painter: const _CardGlowPainter(),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final artWidth = math.min(
                        120.0,
                        constraints.maxWidth * 0.34,
                      );
                      return Row(
                        children: [
                          Expanded(child: summary),
                          if (constraints.maxWidth >= 260) ...[
                            const SizedBox(width: 8),
                            ExcludeSemantics(
                              child: CustomPaint(
                                size: Size(artWidth, artWidth * 0.85),
                                painter: const HouseIllustrationPainter(),
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  Divider(color: onCard.withValues(alpha: 0.2), height: 1),
                  const SizedBox(height: 16),
                  _StatsRow(
                    color: onCard,
                    stats: [
                      (
                        Icons.account_balance_wallet_outlined,
                        'Principal',
                        isValid ? formatInr(result.principal) : '—',
                      ),
                      (
                        Icons.percent_rounded,
                        'Total Interest',
                        isValid ? formatInr(result.totalInterest) : '—',
                      ),
                      (
                        Icons.calendar_month_outlined,
                        'Total Payable',
                        isValid ? formatInr(result.totalPayable) : '—',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmiBadge extends StatelessWidget {
  const _EmiBadge();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_outline,
              size: 18,
              color: Colors.white,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'Your Monthly EMI',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

typedef _StatData = (IconData icon, String label, String value);

/// Principal, total interest and total payable side by side. With large text
/// they are listed one per line instead.
class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats, required this.color});

  final List<_StatData> stats;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final labelStyle = textTheme.bodySmall?.copyWith(
      color: color.withValues(alpha: 0.78),
    );
    final valueStyle = textTheme.titleSmall?.copyWith(
      color: color,
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final iconColor = color.withValues(alpha: 0.9);
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 14 * 1.3;

    if (largeText) {
      return Column(
        children: [
          for (final (icon, label, value) in stats)
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(icon, size: 20, color: iconColor),
                    const SizedBox(width: 8),
                    Expanded(child: Text(label, style: labelStyle)),
                    const SizedBox(width: 8),
                    Flexible(child: Text(value, style: valueStyle)),
                  ],
                ),
              ),
            ),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // Narrow cards put each icon above its text to leave room for amounts.
        final iconOnTop = constraints.maxWidth < 360;
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, (icon, label, value)) in stats.indexed) ...[
                if (index > 0)
                  VerticalDivider(
                    width: 20,
                    thickness: 1,
                    color: color.withValues(alpha: 0.2),
                  ),
                Expanded(
                  child: MergeSemantics(
                    child: Flex(
                      direction: iconOnTop ? Axis.vertical : Axis.horizontal,
                      crossAxisAlignment: iconOnTop
                          ? CrossAxisAlignment.start
                          : CrossAxisAlignment.center,
                      children: [
                        Icon(icon, size: 20, color: iconColor),
                        SizedBox(
                          width: iconOnTop ? 0 : 8,
                          height: iconOnTop ? 6 : 0,
                        ),
                        Flexible(
                          fit: iconOnTop ? FlexFit.loose : FlexFit.tight,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _ScaleDownText(label, style: labelStyle),
                              const SizedBox(height: 2),
                              _ScaleDownText(value, style: valueStyle),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ScaleDownText extends StatelessWidget {
  const _ScaleDownText(this.text, {this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(text, style: style, maxLines: 1),
    );
  }
}

/// Soft light circles in the top-right corner of the EMI card.
class _CardGlowPainter extends CustomPainter {
  const _CardGlowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.06);
    canvas.drawCircle(
      Offset(size.width * 0.92, -size.height * 0.05),
      size.height * 0.75,
      paint,
    );
    canvas.drawCircle(
      Offset(size.width * 1.02, size.height * 0.2),
      size.height * 0.45,
      paint,
    );
  }

  @override
  bool shouldRepaint(_CardGlowPainter oldDelegate) => false;
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.result, this.onInsightTap});

  final EmiResult result;
  final VoidCallback? onInsightTap;

  static const _barHeight = 14.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final principalPercent = result.principalShare * 100;
    final interestPercent = 100 - principalPercent;
    final labelStyle = theme.textTheme.labelLarge!.copyWith(
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final textScaler = MediaQuery.textScalerOf(context);
    final chartHeight = BreakdownBarPainter.heightFor(
      labelStyle,
      textScaler,
      barHeight: _barHeight,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionHeader(
              icon: Icons.bar_chart_rounded,
              title: 'Principal vs Interest',
            ),
            const SizedBox(height: 20),
            Semantics(
              label:
                  'Breakdown of total payable: principal '
                  '${trimDecimals(principalPercent, 1)}%, interest '
                  '${trimDecimals(interestPercent, 1)}%',
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: result.principalShare),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                builder: (context, share, _) => CustomPaint(
                  size: Size(double.infinity, chartHeight),
                  painter: BreakdownBarPainter(
                    principalShare: share,
                    principalColor: AppColors.primary,
                    interestColor: AppColors.mintStrong,
                    interestBubbleColor: AppColors.bubble,
                    labelStyle: labelStyle,
                    textScaler: textScaler,
                    barHeight: _barHeight,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _LegendItem(
                    color: AppColors.primary,
                    label: 'Principal',
                    percent: principalPercent,
                    amount: result.principal,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _LegendItem(
                    color: AppColors.mintStrong,
                    label: 'Interest',
                    percent: interestPercent,
                    amount: result.totalInterest,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _InsightLine(result: result, onTap: onInsightTap),
          ],
        ),
      ),
    );
  }
}

/// Draws total payable as one rounded bar — principal from the left over an
/// interest-coloured track — with a percentage bubble above each part.
/// Fills whatever width the parent gives it.
class BreakdownBarPainter extends CustomPainter {
  BreakdownBarPainter({
    required this.principalShare,
    required this.principalColor,
    required this.interestColor,
    required this.interestBubbleColor,
    required this.labelStyle,
    this.textScaler = TextScaler.noScaling,
    this.barHeight = 14,
  });

  /// From 0 to 1.
  final double principalShare;
  final Color principalColor;
  final Color interestColor;
  final Color interestBubbleColor;
  final TextStyle labelStyle;
  final TextScaler textScaler;
  final double barHeight;

  static const _padH = 10.0;
  static const _padV = 5.0;
  static const _pointer = 6.0;
  static const _bubbleGap = 6.0;
  static const _minBubbleSpacing = 8.0;

  /// The height needed for the bubbles and the bar.
  static double heightFor(
    TextStyle labelStyle,
    TextScaler textScaler, {
    double barHeight = 14,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: '0%', style: labelStyle),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout();
    final height =
        painter.height + 2 * _padV + _pointer + _bubbleGap + barHeight;
    painter.dispose();
    return height;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final share = principalShare.clamp(0.0, 1.0);
    final width = size.width;
    final barTop = size.height - barHeight;
    final radius = Radius.circular(barHeight / 2);
    final principalWidth = width * share;

    canvas.drawRRect(
      RRect.fromLTRBR(0, barTop, width, size.height, radius),
      Paint()..color = interestColor,
    );
    if (principalWidth > 0) {
      canvas.drawRRect(
        RRect.fromLTRBR(0, barTop, principalWidth, size.height, radius),
        Paint()..color = principalColor,
      );
    }

    final principalPercent = share * 100;
    final showPrincipal = principalPercent >= 0.05;
    final showInterest = 100 - principalPercent >= 0.05;
    final principalText = _layout(
      '${trimDecimals(principalPercent, 1)}%',
      Colors.white,
    );
    final interestText = _layout(
      '${trimDecimals(100 - principalPercent, 1)}%',
      labelStyle.color ?? AppColors.ink,
    );
    final principalBubbleWidth = principalText.width + 2 * _padH;
    final interestBubbleWidth = interestText.width + 2 * _padH;

    // Each bubble sits over the middle of its part of the bar, kept inside
    // the chart and pushed apart if the two would overlap.
    final principalAnchor = principalWidth / 2;
    final interestAnchor = (principalWidth + width) / 2;
    var principalCenter = _clampCenter(
      principalAnchor,
      principalBubbleWidth,
      width,
    );
    var interestCenter = _clampCenter(
      interestAnchor,
      interestBubbleWidth,
      width,
    );
    if (showPrincipal && showInterest) {
      final minDistance =
          (principalBubbleWidth + interestBubbleWidth) / 2 + _minBubbleSpacing;
      if (interestCenter - principalCenter < minDistance) {
        final middle = (principalCenter + interestCenter) / 2;
        principalCenter = middle - minDistance / 2;
        interestCenter = middle + minDistance / 2;
        if (principalCenter < principalBubbleWidth / 2) {
          principalCenter = principalBubbleWidth / 2;
          interestCenter = principalCenter + minDistance;
        }
        if (interestCenter > width - interestBubbleWidth / 2) {
          interestCenter = width - interestBubbleWidth / 2;
          principalCenter = interestCenter - minDistance;
        }
      }
    }

    final bubbleHeight = principalText.height + 2 * _padV;
    final bubbleTop = barTop - _bubbleGap - _pointer - bubbleHeight;
    if (showPrincipal) {
      _drawBubble(
        canvas,
        principalText,
        centerX: principalCenter,
        anchorX: principalAnchor,
        top: bubbleTop,
        height: bubbleHeight,
        color: principalColor,
      );
    }
    if (showInterest) {
      _drawBubble(
        canvas,
        interestText,
        centerX: interestCenter,
        anchorX: interestAnchor,
        top: bubbleTop,
        height: bubbleHeight,
        color: interestBubbleColor,
      );
    }
    principalText.dispose();
    interestText.dispose();
  }

  TextPainter _layout(String text, Color color) => TextPainter(
    text: TextSpan(
      text: text,
      style: labelStyle.copyWith(color: color),
    ),
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
  )..layout();

  static double _clampCenter(double center, double bubbleWidth, double width) {
    if (bubbleWidth >= width) return width / 2;
    return center.clamp(bubbleWidth / 2, width - bubbleWidth / 2);
  }

  void _drawBubble(
    Canvas canvas,
    TextPainter text, {
    required double centerX,
    required double anchorX,
    required double top,
    required double height,
    required Color color,
  }) {
    final bubbleWidth = text.width + 2 * _padH;
    final rect = Rect.fromLTWH(
      centerX - bubbleWidth / 2,
      top,
      bubbleWidth,
      height,
    );
    final paint = Paint()..color = color;
    final cornerRadius = height / 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(cornerRadius)),
      paint,
    );

    // The pointer stays under the bubble's straight edge.
    final pointerX = anchorX
        .clamp(
          rect.left + cornerRadius,
          math.max(rect.left + cornerRadius, rect.right - cornerRadius),
        )
        .toDouble();
    canvas.drawPath(
      Path()
        ..moveTo(pointerX - _pointer, rect.bottom - 0.5)
        ..lineTo(pointerX + _pointer, rect.bottom - 0.5)
        ..lineTo(pointerX, rect.bottom + _pointer)
        ..close(),
      paint,
    );
    text.paint(canvas, Offset(rect.left + _padH, top + _padV));
  }

  @override
  bool shouldRepaint(BreakdownBarPainter oldDelegate) =>
      oldDelegate.principalShare != principalShare ||
      oldDelegate.principalColor != principalColor ||
      oldDelegate.interestColor != interestColor ||
      oldDelegate.interestBubbleColor != interestBubbleColor ||
      oldDelegate.labelStyle != labelStyle ||
      oldDelegate.textScaler != textScaler ||
      oldDelegate.barHeight != barHeight;
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    required this.percent,
    required this.amount,
  });

  final Color color;
  final String label;
  final double percent;
  final double amount;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: DecoratedBox(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: const SizedBox.square(dimension: 14),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$label  •  ${trimDecimals(percent, 1)}%',
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formatInr(amount),
                  style: textTheme.bodyLarge?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightLine extends StatelessWidget {
  const _InsightLine({required this.result, this.onTap});

  final EmiResult result;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: onTap != null,
      hint: onTap == null ? null : 'Shows ways to pay less interest',
      child: Material(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                const Icon(
                  Icons.lightbulb_outline,
                  size: 22,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(text: 'Interest is '),
                        TextSpan(
                          text:
                              '${trimDecimals(result.interestPercentOfLoan, 1)}%',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const TextSpan(text: ' of your loan amount.'),
                      ],
                    ),
                    style: textTheme.bodyMedium,
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right, color: AppColors.primary),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
