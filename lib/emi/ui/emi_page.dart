import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app_theme.dart';
import '../cubit/emi_cubit.dart';
import 'loan_inputs.dart';
import 'result_section.dart';
import 'tips_and_schedule.dart';

/// Below this width: one column, results first.
const double phoneMaxWidth = 600;

/// Above this width: content is centred and capped at [webContentMaxWidth].
const double tabletMaxWidth = 1024;
const double webContentMaxWidth = 1100;

class EmiPage extends StatelessWidget {
  const EmiPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EmiCubit(),
      child: const AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          body: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.backgroundTop, AppColors.background],
                stops: [0, 0.4],
              ),
            ),
            child: SafeArea(child: _ResponsiveBody()),
          ),
        ),
      ),
    );
  }
}

/// One set of section widgets, arranged by available width — the screen is
/// not duplicated per device type.
class _ResponsiveBody extends StatefulWidget {
  const _ResponsiveBody();

  @override
  State<_ResponsiveBody> createState() => _ResponsiveBodyState();
}

class _ResponsiveBodyState extends State<_ResponsiveBody> {
  final _tipsKey = GlobalKey();

  void _showTips() {
    final tipsContext = _tipsKey.currentContext;
    if (tipsContext == null) return;
    Scrollable.ensureVisible(
      tipsContext,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      alignment: 0.05,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isPhone = width < phoneMaxWidth;
        final gap = isPhone ? 16.0 : 20.0;
        final padding = isPhone
            ? 16.0
            : width <= tabletMaxWidth
            ? 24.0
            : 32.0;

        const inputs = LoanInputs();
        final results = ResultSection(onInsightTap: _showTips);
        final tips = SavingsTipsSection(key: _tipsKey);

        final content = isPhone
            ? _Stack(gap: gap, children: [results, inputs, tips])
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: _Stack(gap: gap, children: const [inputs]),
                  ),
                  SizedBox(width: gap),
                  Expanded(
                    flex: 6,
                    child: _Stack(gap: gap, children: [results, tips]),
                  ),
                ],
              );

        return SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(padding, 12, padding, padding),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: webContentMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _Header(),
                  SizedBox(height: isPhone ? 20 : 28),
                  content,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFD5EFE5), Color(0xFFB9E2D2)],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.15),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const SizedBox.square(
            dimension: 56,
            child: Icon(
              Icons.calculate_rounded,
              size: 32,
              color: AppColors.primary,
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
                  'EMI Calculator',
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                'Plan your loan better, smarter',
                style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        const _InfoButton(),
      ],
    );
  }
}

class _InfoButton extends StatelessWidget {
  const _InfoButton();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.85),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IconButton(
        tooltip: 'How EMI is calculated',
        icon: const Icon(Icons.info_outline_rounded, color: AppColors.primary),
        onPressed: () => showDialog<void>(
          context: context,
          builder: (context) => const _FormulaDialog(),
        ),
      ),
    );
  }
}

class _FormulaDialog extends StatelessWidget {
  const _FormulaDialog();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AlertDialog(
      scrollable: true,
      title: const Text('How EMI is calculated'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'EMI = P × r × (1 + r)ⁿ ÷ ((1 + r)ⁿ − 1)',
                style: textTheme.titleSmall?.copyWith(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'P is the loan amount, r is the monthly interest rate '
            '(yearly rate ÷ 12 ÷ 100) and n is the number of monthly '
            'installments.',
            style: textTheme.bodyMedium,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Got it'),
        ),
      ],
    );
  }
}

class _Stack extends StatelessWidget {
  const _Stack({required this.gap, required this.children});

  final double gap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: children,
    );
  }
}
