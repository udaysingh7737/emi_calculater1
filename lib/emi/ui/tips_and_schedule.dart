import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app_theme.dart';
import '../../core/format.dart';
import '../cubit/emi_cubit.dart';
import '../domain/emi_calculator.dart';
import '../domain/models.dart';
import 'common.dart';
import 'illustrations.dart';

/// Prepayment ideas, biggest interest saving first.
class SavingsTipsSection extends StatelessWidget {
  const SavingsTipsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EmiCubit, EmiState>(
      buildWhen: (previous, current) =>
          previous.result != current.result || previous.tips != current.tips,
      builder: (context, state) {
        final result = state.result;
        if (result == null) return const SizedBox.shrink();
        final tips = state.tips;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _TipsHeader(),
            const SizedBox(height: 16),
            if (tips.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'None of the prepayment options would save more than '
                    '${formatInr(EmiCalculator.minimumSavingToShow)} on '
                    'this loan.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
            for (final (index, tip) in tips.indexed) ...[
              if (index > 0) const SizedBox(height: 14),
              _TipCard(
                tip: tip,
                result: result,
                recommended: index == 0 && tips.length > 1,
              ),
            ],
            const SizedBox(height: 16),
            const _ProTip(),
          ],
        );
      },
    );
  }
}

class _TipsHeader extends StatelessWidget {
  const _TipsHeader();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFDDF1E8), Color(0xFFC6E8DA)],
              ),
            ),
            child: SizedBox.square(
              dimension: 60,
              child: Icon(
                Icons.lightbulb_outline_rounded,
                size: 32,
                color: AppColors.primaryDark,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Ways to pay less interest',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Smart options to reduce your loan burden',
                  style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                ),
              ],
            ),
          ),
          if (constraints.maxWidth >= 380) ...[
            const SizedBox(width: 8),
            const ExcludeSemantics(
              child: CustomPaint(
                size: Size(96, 76),
                painter: DiscountTagIllustrationPainter(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({
    required this.tip,
    required this.result,
    required this.recommended,
  });

  final SavingsTip tip;
  final EmiResult result;
  final bool recommended;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final emi = result.emi;
    final step = EmiCalculator.emiStepUpPercent;
    final extra = EmiCalculator.extraPaymentPerMonth;

    final (icon, art, title, detail, emiLabel, newEmi) = switch (tip.kind) {
      SavingsTipKind.extraEveryMonth => (
        Icons.add_card_outlined,
        Icons.account_balance_wallet_rounded,
        'Pay ${formatInr(extra)} extra every month',
        'On top of your ${formatInr(emi)} EMI, from the first month.',
        'New EMI',
        emi + extra,
      ),
      SavingsTipKind.extraEmiEveryYear => (
        Icons.edit_calendar_outlined,
        Icons.event_available_rounded,
        'Pay one extra EMI every year',
        'An extra ${formatInr(emi)} with every 12th installment.',
        'Monthly EMI',
        emi,
      ),
      SavingsTipKind.emiStepUpEveryYear => (
        Icons.trending_up_rounded,
        Icons.bar_chart_rounded,
        'Increase your EMI by ${trimDecimals(step)}% every year',
        '${formatInr(emi)} in year 1, '
            '${formatInr(emi * (1 + step / 100))} in year 2, and so on.',
        'EMI in year 1',
        emi,
      ),
    };

    final newInterest = (result.totalInterest - tip.interestSaved).clamp(
      0.0,
      double.infinity,
    );
    final percentLess = result.totalInterest == 0
        ? 0.0
        : tip.interestSaved / result.totalInterest * 100;

    return Card(
      shape: recommended
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: const BorderSide(color: AppColors.primary, width: 1.6),
            )
          : null,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(18, recommended ? 40 : 18, 18, 18),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 480;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconTile(icon: icon, size: 52, iconSize: 28),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                detail,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (wide) ...[
                          const SizedBox(width: 8),
                          _ArtIcon(icon: art),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Divider(height: 1, color: AppColors.border),
                    const SizedBox(height: 14),
                    _TipNumbers(
                      wide: wide,
                      emiLabel: emiLabel,
                      newEmi: newEmi,
                      newInterest: newInterest,
                      percentLess: percentLess,
                      saved: tip.interestSaved,
                    ),
                    if (tip.monthsSaved > 0) ...[
                      const SizedBox(height: 14),
                      Center(child: _SoonerPill(months: tip.monthsSaved)),
                    ],
                  ],
                );
              },
            ),
          ),
          if (recommended)
            const PositionedDirectional(
              top: 0,
              end: 0,
              child: _RecommendedBadge(),
            ),
        ],
      ),
    );
  }
}

/// New EMI, total interest after the tip, and the amount saved. Side by side
/// on wide cards; the saving moves under the other two on narrow ones.
class _TipNumbers extends StatelessWidget {
  const _TipNumbers({
    required this.wide,
    required this.emiLabel,
    required this.newEmi,
    required this.newInterest,
    required this.percentLess,
    required this.saved,
  });

  final bool wide;
  final String emiLabel;
  final double newEmi;
  final double newInterest;
  final double percentLess;
  final double saved;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final valueStyle = textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w800,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    final emiMetric = _Metric(
      label: emiLabel,
      semanticsValue: '${formatInr(newEmi)} per month',
      value: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: formatInr(newEmi)),
            TextSpan(
              text: ' /month',
              style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
            ),
          ],
        ),
        style: valueStyle,
      ),
    );
    final interestMetric = _Metric(
      label: 'Total Interest',
      semanticsValue: '${formatInr(newInterest)}, ${percentLess.round()}% less',
      value: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(formatInr(newInterest), style: valueStyle),
          const SizedBox(width: 8),
          _DropBadge(percent: percentLess),
        ],
      ),
    );
    final numbers = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: emiMetric),
          const VerticalDivider(width: 24, color: AppColors.border),
          Expanded(child: interestMetric),
        ],
      ),
    );
    final saveBox = _SaveBox(saved: saved);

    if (wide) {
      return Row(
        children: [
          Expanded(child: numbers),
          const SizedBox(width: 12),
          saveBox,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [numbers, const SizedBox(height: 12), saveBox],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.semanticsValue,
  });

  final String label;
  final Widget value;
  final String semanticsValue;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label: $semanticsValue',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: value,
          ),
        ],
      ),
    );
  }
}

class _DropBadge extends StatelessWidget {
  const _DropBadge({required this.percent});

  final double percent;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.arrow_downward_rounded,
              size: 16,
              color: AppColors.primary,
            ),
            const SizedBox(width: 2),
            Text(
              '${percent.round()}%',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SaveBox extends StatelessWidget {
  const _SaveBox({required this.saved});

  final double saved;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.mint,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_rounded,
                size: 28,
                color: AppColors.primary,
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('You save', style: textTheme.bodyMedium),
                    Text(
                      formatInr(saved),
                      style: textTheme.titleMedium?.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SoonerPill extends StatelessWidget {
  const _SoonerPill({required this.months});

  final int months;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.calendar_month_outlined,
              size: 18,
              color: AppColors.primary,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'Loan ends ${formatTenure(months)} sooner',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.primaryDark,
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

class _RecommendedBadge extends StatelessWidget {
  const _RecommendedBadge();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadiusDirectional.only(
          bottomStart: Radius.circular(16),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 7, 16, 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, size: 18, color: Colors.white),
            const SizedBox(width: 6),
            Text(
              'Recommended',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A large faded icon on a soft blob, shown on wide tip cards.
class _ArtIcon extends StatelessWidget {
  const _ArtIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              AppColors.mintStrong.withValues(alpha: 0.7),
              AppColors.mint.withValues(alpha: 0),
            ],
          ),
        ),
        child: SizedBox.square(
          dimension: 72,
          child: Icon(icon, size: 44, color: AppColors.primary),
        ),
      ),
    );
  }
}

class _ProTip extends StatelessWidget {
  const _ProTip();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.mint,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.mintStrong),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryDark,
                ),
                child: SizedBox.square(
                  dimension: 36,
                  child: Icon(
                    Icons.info_outline_rounded,
                    size: 20,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pro Tip',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Even small extra payments can save you a big amount '
                      'on interest.',
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
