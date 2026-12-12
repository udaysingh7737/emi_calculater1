import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app_theme.dart';
import '../../core/format.dart';
import '../cubit/emi_cubit.dart';
import '../domain/loan_validator.dart';
import '../domain/models.dart';
import 'common.dart';
import 'illustrations.dart';

/// Presets, then amount, rate and tenure — each a text field plus a slider —
/// and a summary of the allowed ranges.
class LoanInputs extends StatelessWidget {
  const LoanInputs({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        painter: const _CornerGlowPainter(),
        child: const Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CardHeader(),
              SizedBox(height: 20),
              _PresetCards(),
              SizedBox(height: 28),
              _AmountInput(),
              SizedBox(height: 24),
              _RateInput(),
              SizedBox(height: 24),
              _TenureInput(),
              SizedBox(height: 24),
              _LimitsStrip(),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardHeader extends StatelessWidget {
  const _CardHeader();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        const IconTile(
          icon: Icons.description_outlined,
          size: 56,
          iconSize: 30,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'Loan details',
                  style: textTheme.headlineSmall?.copyWith(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                'Choose your loan type and amount',
                style: textTheme.bodyLarge?.copyWith(color: AppColors.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A soft mint circle in the card's top-right corner.
class _CornerGlowPainter extends CustomPainter {
  const _CornerGlowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      Offset(size.width + 10, 40),
      110,
      Paint()..color = AppColors.mint.withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(_CornerGlowPainter oldDelegate) => false;
}

/// How a loan type card arranges its content.
enum _CardLayout {
  /// Icon, text and picture in one line (roomy cards).
  wide,

  /// Icon beside the text, picture under it (phone-width cards).
  narrow,

  /// Everything stacked (very large text).
  stacked,
}

/// The three loan types as selectable cards, two per row.
class _PresetCards extends StatelessWidget {
  const _PresetCards();

  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    final active = context.select((EmiCubit cubit) => cubit.state.activePreset);
    final largeText = MediaQuery.textScalerOf(context).scale(14) > 14 * 1.3;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - _gap) / 2;
        final layout = largeText
            ? _CardLayout.stacked
            : cardWidth >= 260
            ? _CardLayout.wide
            : _CardLayout.narrow;
        final cards = [
          for (final preset in LoanPreset.values)
            _PresetCard(
              preset: preset,
              selected: preset == active,
              layout: layout,
              onTap: () {
                FocusScope.of(context).unfocus();
                context.read<EmiCubit>().presetSelected(preset);
              },
            ),
        ];
        final rows = <Widget>[];
        for (var i = 0; i < cards.length; i += 2) {
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: cards[i]),
                  const SizedBox(width: _gap),
                  Expanded(
                    child: i + 1 < cards.length
                        ? cards[i + 1]
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _gap,
          children: rows,
        );
      },
    );
  }
}

class _PresetCard extends StatelessWidget {
  const _PresetCard({
    required this.preset,
    required this.selected,
    required this.layout,
    required this.onTap,
  });

  final LoanPreset preset;
  final bool selected;
  final _CardLayout layout;
  final VoidCallback onTap;

  static const _radius = 18.0;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (icon, title, subtitle, art) = switch (preset) {
      LoanPreset.personal => (
        Icons.person_outline_rounded,
        'Personal Loan',
        'For your personal needs',
        null,
      ),
      LoanPreset.car => (
        Icons.directions_car_filled_outlined,
        'Car Loan',
        'Drive your dream',
        const CarIllustrationPainter(),
      ),
      LoanPreset.home => (
        Icons.home_outlined,
        'Home Loan',
        'Own your dream home',
        const HouseIllustrationPainter(),
      ),
    };
    final wide = layout == _CardLayout.wide;

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: textTheme.titleMedium?.copyWith(
            fontSize: wide ? 18 : 16,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: textTheme.bodySmall?.copyWith(
            fontSize: wide ? 13 : 12,
            color: AppColors.muted,
          ),
        ),
      ],
    );
    final iconWidget = Icon(
      icon,
      size: wide ? 38 : 30,
      color: AppColors.primary,
    );
    Widget artWidget(Size size) => ExcludeSemantics(
      child: CustomPaint(size: size, painter: art),
    );

    final Widget content = switch (layout) {
      _CardLayout.wide => Row(
        children: [
          iconWidget,
          const SizedBox(width: 14),
          Expanded(child: text),
          if (art != null) ...[
            const SizedBox(width: 6),
            Align(
              alignment: Alignment.bottomRight,
              child: artWidget(const Size(72, 46)),
            ),
          ],
        ],
      ),
      _CardLayout.narrow => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            // Keeps the title clear of the ring in the corner.
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: Row(
              children: [
                iconWidget,
                const SizedBox(width: 10),
                Expanded(child: text),
              ],
            ),
          ),
          if (art != null) ...[
            const Spacer(),
            Align(
              alignment: AlignmentDirectional.bottomEnd,
              child: artWidget(const Size(58, 36)),
            ),
          ],
        ],
      ),
      _CardLayout.stacked => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [iconWidget, const SizedBox(height: 8), text],
      ),
    };

    return Tooltip(
      message:
          '${formatInrCompact(preset.amount)} at '
          '${trimDecimals(preset.annualRate)}% for ${preset.years} years',
      child: Semantics(
        selected: selected,
        inMutuallyExclusiveGroup: true,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(_radius),
                  gradient: selected
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFE3F4ED), Color(0xFFF7FCFA)],
                        )
                      : null,
                  color: selected ? null : Colors.white,
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.border,
                    width: selected ? 2 : 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(
                        alpha: selected ? 0.22 : 0.07,
                      ),
                      blurRadius: selected ? 18 : 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(_radius),
                child: Padding(
                  padding: wide
                      ? const EdgeInsets.fromLTRB(18, 18, 14, 14)
                      : const EdgeInsets.fromLTRB(12, 16, 10, 10),
                  child: content,
                ),
              ),
            ),
            // The ✓ badge sits over the corner; the empty ring sits inside it.
            if (selected)
              const PositionedDirectional(
                top: -9,
                end: -9,
                child: _SelectionMark(selected: true),
              )
            else
              const PositionedDirectional(
                top: 10,
                end: 10,
                child: _SelectionMark(selected: false),
              ),
          ],
        ),
      ),
    );
  }
}

/// A green ✓ badge when selected, an empty ring when not.
class _SelectionMark extends StatelessWidget {
  const _SelectionMark({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    if (!selected) {
      return Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(color: AppColors.fieldBorder, width: 1.6),
        ),
      );
    }
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary,
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: const Icon(Icons.check_rounded, size: 18, color: Colors.white),
    );
  }
}

/// The allowed range of each input, in one strip.
class _LimitsStrip extends StatelessWidget {
  const _LimitsStrip();

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        Icons.toll_outlined,
        'Loan Range',
        '${formatInr(LoanValidator.minAmount)} – '
            '${formatInrCompact(LoanValidator.maxAmount)}',
      ),
      (
        Icons.percent_rounded,
        'Interest Rate',
        '${trimDecimals(LoanValidator.minRate)}% – '
            '${trimDecimals(LoanValidator.maxRate)}% p.a.',
      ),
      (
        Icons.calendar_month_outlined,
        'Tenure',
        '${LoanValidator.minYears} – ${LoanValidator.maxYears} years',
      ),
    ];
    final textTheme = Theme.of(context).textTheme;

    Widget item((IconData, String, String) data) {
      final (icon, label, value) = data;
      return MergeSemantics(
        child: Row(
          children: [
            Icon(icon, size: 28, color: AppColors.primary),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                  Text(
                    value,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceTint,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final largeText =
                MediaQuery.textScalerOf(context).scale(14) > 14 * 1.3;
            if (constraints.maxWidth < 520 || largeText) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [for (final data in items) item(data)],
              );
            }
            return IntrinsicHeight(
              child: Row(
                children: [
                  for (final (index, data) in items.indexed) ...[
                    if (index > 0)
                      const VerticalDivider(width: 24, color: AppColors.border),
                    Expanded(child: item(data)),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AmountInput extends StatelessWidget {
  const _AmountInput();

  static final _scale = _SliderScale.logarithmic(
    min: LoanValidator.minAmount,
    max: LoanValidator.maxAmount,
    divisions: 400,
    snap: _snapAmount,
  );

  /// Rounds slider amounts to steps a person would pick: ₹31,43,872 → ₹31,50,000.
  static double _snapAmount(double value) {
    final step = value < 1e4
        ? 100
        : value < 1e5
        ? 1000
        : value < 1e6
        ? 5000
        : 50000;
    return (value / step).round() * step.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final (text, error, value) = context.select(
      (EmiCubit cubit) =>
          (cubit.state.amountText, cubit.state.amountError, cubit.state.amount),
    );
    return _NumberSliderField(
      label: 'Loan amount',
      description: 'Select or enter your desired loan amount',
      icon: Icons.currency_rupee_rounded,
      text: text,
      errorText: error,
      value: value,
      prefixText: '₹',
      keyboardType: TextInputType.number,
      inputFormatters: [_IndianAmountFormatter()],
      scale: _scale,
      fieldText: formatAmountInput,
      sliderLabel: formatInr,
      minLabel: formatInrCompact(LoanValidator.minAmount),
      maxLabel: formatInrCompact(LoanValidator.maxAmount),
      onChanged: context.read<EmiCubit>().amountChanged,
    );
  }
}

class _RateInput extends StatelessWidget {
  const _RateInput();

  static final _scale = _SliderScale.linear(
    min: LoanValidator.minRate,
    max: LoanValidator.maxRate,
    step: 0.1,
  );

  @override
  Widget build(BuildContext context) {
    final (text, error, value) = context.select(
      (EmiCubit cubit) =>
          (cubit.state.rateText, cubit.state.rateError, cubit.state.rate),
    );
    return _NumberSliderField(
      label: 'Interest rate',
      description: 'Yearly rate charged by your lender',
      icon: Icons.percent_rounded,
      text: text,
      errorText: error,
      value: value,
      suffixText: '%',
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [_decimalFormatter(maxWhole: 2, maxDecimals: 2)],
      scale: _scale,
      fieldText: (value) => trimDecimals(value),
      sliderLabel: (value) => '${trimDecimals(value)}%',
      minLabel: '${trimDecimals(LoanValidator.minRate)}%',
      maxLabel: '${trimDecimals(LoanValidator.maxRate)}%',
      onChanged: context.read<EmiCubit>().rateChanged,
    );
  }
}

class _TenureInput extends StatelessWidget {
  const _TenureInput();

  static final _yearsScale = _SliderScale.linear(
    min: LoanValidator.minYears.toDouble(),
    max: LoanValidator.maxYears.toDouble(),
    step: 1,
  );
  static final _monthsScale = _SliderScale.linear(
    min: LoanValidator.minMonths.toDouble(),
    max: LoanValidator.maxMonths.toDouble(),
    step: 1,
  );

  @override
  Widget build(BuildContext context) {
    final (text, error, months, unit) = context.select(
      (EmiCubit cubit) => (
        cubit.state.tenureText,
        cubit.state.tenureError,
        cubit.state.tenureMonths,
        cubit.state.tenureUnit,
      ),
    );
    final inYears = unit == TenureUnit.years;
    final value = months == null ? null : (inYears ? months / 12 : months);

    return _NumberSliderField(
      // A new field per unit: the old one's pending slider update (in the
      // old unit) is dropped when it is disposed.
      key: ValueKey(unit),
      label: 'Loan tenure',
      description: 'How long you will take to repay',
      icon: Icons.calendar_month_outlined,
      trailing: SegmentedButton<TenureUnit>(
        segments: const [
          ButtonSegment(value: TenureUnit.years, label: Text('Years')),
          ButtonSegment(value: TenureUnit.months, label: Text('Months')),
        ],
        selected: {unit},
        showSelectedIcon: false,
        onSelectionChanged: (selection) {
          FocusScope.of(context).unfocus();
          context.read<EmiCubit>().tenureUnitChanged(selection.first);
        },
      ),
      text: text,
      errorText: error,
      value: value?.toDouble(),
      suffixText: inYears ? 'years' : 'months',
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(3),
      ],
      scale: inYears ? _yearsScale : _monthsScale,
      fieldText: (value) => '${value.round()}',
      sliderLabel: (value) =>
          formatTenure(inYears ? value.round() * 12 : value.round()),
      minLabel: inYears ? '1 yr' : '1 mo',
      maxLabel: inYears ? '30 yrs' : '360 mo',
      onChanged: context.read<EmiCubit>().tenureChanged,
    );
  }
}

/// A text field with a slider under it, both editing the same number.
///
/// Typing is sent to the cubit straight away (validation is instant). Slider
/// drags move the thumb and the text at once, but reach the cubit only after
/// 150 ms without movement, or when the drag ends.
class _NumberSliderField extends StatefulWidget {
  const _NumberSliderField({
    super.key,
    required this.label,
    required this.text,
    required this.errorText,
    required this.value,
    required this.keyboardType,
    required this.inputFormatters,
    required this.scale,
    required this.fieldText,
    required this.sliderLabel,
    required this.minLabel,
    required this.maxLabel,
    required this.onChanged,
    required this.icon,
    required this.description,
    this.trailing,
    this.prefixText,
    this.suffixText,
  });

  final String label;
  final String description;
  final IconData icon;

  /// Shown at the end of the label row, e.g. the Years/Months toggle.
  final Widget? trailing;

  /// The field text held by the cubit.
  final String text;
  final String? errorText;

  /// The last valid value, or null while the text is invalid. The slider keeps
  /// its position while this is null.
  final double? value;

  final TextInputType keyboardType;
  final List<TextInputFormatter> inputFormatters;
  final _SliderScale scale;
  final String Function(double value) fieldText;
  final String Function(double value) sliderLabel;
  final String minLabel;
  final String maxLabel;
  final ValueChanged<String> onChanged;
  final String? prefixText;
  final String? suffixText;

  @override
  State<_NumberSliderField> createState() => _NumberSliderFieldState();
}

class _NumberSliderFieldState extends State<_NumberSliderField> {
  late final _controller = TextEditingController(text: widget.text);
  final _focusNode = FocusNode();
  final _debouncer = Debouncer();
  late double _position = _positionFor(widget.value);

  double _positionFor(double? value) =>
      value == null ? 0 : widget.scale.toPosition(value);

  @override
  void didUpdateWidget(covariant _NumberSliderField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Text changed outside this field (preset, unit switch): show it.
    if (widget.text != oldWidget.text && widget.text != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.text,
        selection: TextSelection.collapsed(offset: widget.text.length),
      );
    }
    // Value changed by typing or a preset: move the thumb. Skip it when the
    // value came from this slider, so the thumb doesn't jump while dragging.
    final value = widget.value;
    if (value != null &&
        value != oldWidget.value &&
        widget.scale.fromPosition(_position) != value) {
      _position = widget.scale.toPosition(value);
    }
  }

  @override
  void dispose() {
    _debouncer.dispose();
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _startEditing() {
    _focusNode.requestFocus();
    _controller.selection = TextSelection.collapsed(
      offset: _controller.text.length,
    );
  }

  void _onSliderChanged(double position) {
    final text = widget.fieldText(widget.scale.fromPosition(position));
    setState(() => _position = position);
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _debouncer.run(() => widget.onChanged(text));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sliderValue = widget.scale.fromPosition(_position);
    final hintStyle = theme.textTheme.bodyLarge?.copyWith(
      color: AppColors.muted,
    );
    // Big numbers, a little smaller in narrow fields so ₹1 crore still fits.
    TextStyle? fieldStyle(double fontSize) =>
        theme.textTheme.headlineMedium?.copyWith(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
    final affixStyle = theme.textTheme.headlineSmall?.copyWith(
      fontSize: 26,
      color: AppColors.ink,
      fontWeight: FontWeight.w600,
    );
    final prefixText = widget.prefixText;
    final suffixText = widget.suffixText;
    final trailing = widget.trailing;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Label and toggle share a line when they fit; otherwise the toggle
        // moves under the label.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            // The field below carries the label for screen readers.
            ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconTile(icon: widget.icon, size: 44, iconSize: 24),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.label,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          widget.description,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 15,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            // The pencil is a shortcut (tapping the field works too), so it
            // gives way when the field is cramped.
            final showEditButton =
                constraints.maxWidth >= 300 &&
                MediaQuery.textScalerOf(context).scale(14) <= 14 * 1.3;
            return Semantics(
              label: widget.label,
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                keyboardType: widget.keyboardType,
                inputFormatters: widget.inputFormatters,
                textInputAction: TextInputAction.next,
                onChanged: widget.onChanged,
                style: fieldStyle(
                  constraints.maxWidth >= 330
                      ? 32
                      : constraints.maxWidth >= 280
                      ? 26
                      : 22,
                ),
                decoration: InputDecoration(
                  prefixIcon: prefixText == null
                      ? null
                      : Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: 16,
                            end: 8,
                          ),
                          child: Center(
                            widthFactor: 1,
                            child: Text(prefixText, style: affixStyle),
                          ),
                        ),
                  prefixIconConstraints: const BoxConstraints(minHeight: 48),
                  suffixIcon: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 8, end: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (suffixText != null) ...[
                          Text(
                            suffixText,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: AppColors.muted,
                            ),
                          ),
                          SizedBox(width: showEditButton ? 10 : 8),
                        ],
                        if (showEditButton)
                          IconButton(
                            onPressed: _startEditing,
                            tooltip: 'Edit ${widget.label.toLowerCase()}',
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.mint,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 20,
                              color: AppColors.primary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  suffixIconConstraints: const BoxConstraints(minHeight: 48),
                  errorText: widget.errorText,
                  errorMaxLines: 2,
                ),
              ),
            );
          },
        ),
        // Room for the value bubble, which stays visible above the thumb.
        const SizedBox(height: 40),
        Slider(
          value: _position,
          divisions: widget.scale.divisions,
          label: widget.sliderLabel(sliderValue),
          semanticFormatterCallback: (position) =>
              widget.sliderLabel(widget.scale.fromPosition(position)),
          onChangeStart: (_) => FocusScope.of(context).unfocus(),
          onChanged: _onSliderChanged,
          onChangeEnd: (_) => _debouncer.flush(),
        ),
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: Text(widget.minLabel, style: hintStyle)),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    widget.maxLabel,
                    style: hintStyle,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Maps a field's value range onto the slider's 0–1 track.
class _SliderScale {
  const _SliderScale._({
    required this.divisions,
    required this.toPosition,
    required this.fromPosition,
  });

  /// Even steps, e.g. 0–36% in 0.1% steps.
  factory _SliderScale.linear({
    required double min,
    required double max,
    required double step,
  }) {
    final steps = ((max - min) / step).round();
    return _SliderScale._(
      divisions: steps,
      toPosition: (value) => ((value - min) / (max - min)).clamp(0.0, 1.0),
      fromPosition: (position) => min + (position * steps).round() * step,
    );
  }

  /// Equal slider distance for each ×10 in value, so ₹1,000–₹1 crore are all
  /// reachable on one track.
  factory _SliderScale.logarithmic({
    required double min,
    required double max,
    required int divisions,
    required double Function(double value) snap,
  }) {
    final range = math.log(max / min);
    return _SliderScale._(
      divisions: divisions,
      toPosition: (value) => (math.log(value / min) / range).clamp(0.0, 1.0),
      fromPosition: (position) =>
          snap(min * math.exp(position * range)).clamp(min, max),
    );
  }

  final int divisions;
  final double Function(double value) toPosition;
  final double Function(double position) fromPosition;
}

/// Accepts digits plus pasted `₹`, commas and spaces, and regroups the digits
/// as Indian rupees while typing (`1,00,000`). Any other character (letters,
/// `.`, `-`) rejects the edit, so nothing is silently changed.
class _IndianAmountFormatter extends TextInputFormatter {
  static final _allowed = RegExp(r'^[0-9,₹\s]*$');
  static final _nonDigit = RegExp(r'[^0-9]');
  static const _maxDigits = 9; // one more than ₹1 crore, so "too high" shows

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (!_allowed.hasMatch(newValue.text)) return oldValue;

    var text = newValue.text;
    var caret = newValue.selection.isValid
        ? newValue.selection.extentOffset.clamp(0, text.length)
        : text.length;

    // Deleting only a comma would be undone by regrouping and leave the caret
    // stuck, so delete the digit next to it instead.
    final onlyCommaDeleted =
        text.length == oldValue.text.length - 1 &&
        text.replaceAll(_nonDigit, '') ==
            oldValue.text.replaceAll(_nonDigit, '');
    if (onlyCommaDeleted && newValue.selection.isCollapsed) {
      final forwardDelete = oldValue.selection.extentOffset == caret;
      if (forwardDelete && caret < text.length) {
        text = text.substring(0, caret) + text.substring(caret + 1);
      } else if (!forwardDelete && caret > 0) {
        text = text.substring(0, caret - 1) + text.substring(caret);
        caret -= 1;
      }
    }

    final digits = text.replaceAll(_nonDigit, '');
    if (digits.isEmpty) return TextEditingValue.empty;
    if (digits.length > _maxDigits) return oldValue;

    // Put the caret back with the same number of digits to its right.
    final digitsAfterCaret = text
        .substring(caret)
        .replaceAll(_nonDigit, '')
        .length;
    final formatted = groupIndian(digits);
    var offset = formatted.length;
    for (var remaining = digitsAfterCaret; remaining > 0;) {
      offset--;
      if (formatted[offset] != ',') remaining--;
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}

/// Accepts numbers with up to [maxWhole] digits before the point and
/// [maxDecimals] after it (`12.75`). Any other edit is rejected.
TextInputFormatter _decimalFormatter({
  required int maxWhole,
  required int maxDecimals,
}) {
  final pattern = RegExp('^\\d{0,$maxWhole}(\\.\\d{0,$maxDecimals})?\$');
  return TextInputFormatter.withFunction(
    (oldValue, newValue) =>
        pattern.hasMatch(newValue.text) ? newValue : oldValue,
  );
}
