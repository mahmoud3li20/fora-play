import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';
import 'layout.dart';

/// Figma `Form Field` — Default / Focused / Filled / Error.
class AppFormField extends StatefulWidget {
  const AppFormField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.helper,
    this.error,
    this.icon,
    this.keyboardType,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? helper;
  final String? error;
  final IconData? icon;
  final TextInputType? keyboardType;
  final bool readOnly;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final int maxLines;

  @override
  State<AppFormField> createState() => _AppFormFieldState();
}

class _AppFormFieldState extends State<AppFormField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.error != null;
    final borderColor = hasError
        ? AppColors.danger
        : _focus.hasFocus
            ? AppColors.brand
            : Colors.transparent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: AppText.headingS),
        const SizedBox(height: 8),
        AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: AppColors.raised,
            borderRadius: BorderRadius.circular(Radii.md),
            border: Border.all(color: borderColor, width: 1.5),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            crossAxisAlignment: widget.maxLines > 1 ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Padding(
                  padding: EdgeInsets.only(top: widget.maxLines > 1 ? 15 : 0),
                  child: Icon(widget.icon, size: 20, color: AppColors.textSecondary),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  readOnly: widget.readOnly,
                  onTap: widget.onTap,
                  onChanged: widget.onChanged,
                  keyboardType: widget.keyboardType,
                  maxLines: widget.maxLines,
                  minLines: 1,
                  style: AppText.bodyL,
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                    hintText: widget.hint,
                    hintStyle: AppText.bodyL.tertiary,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (hasError || widget.helper != null) ...[
          const SizedBox(height: 6),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (hasError) ...[
              Icon(LucideIcons.circleAlert, size: 14, color: AppColors.danger),
              const SizedBox(width: 6),
            ],
            Expanded(
              child: Text(
                widget.error ?? widget.helper!,
                style: AppText.caption.c(hasError ? AppColors.danger : AppColors.textTertiary),
              ),
            ),
          ]),
        ],
      ],
    );
  }
}

/// Figma `Stepper` — label + hint + − value +.
class StepperRow extends StatelessWidget {
  const StepperRow({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 99,
    this.step = 1,
  });

  final String label;
  final String hint;
  final int value;
  final ValueChanged<int> onChanged;
  final int min, max, step;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(Radii.lg)),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: AppText.headingS),
            const SizedBox(height: 2),
            Text(hint, style: AppText.caption.tertiary),
          ]),
        ),
        _StepButton(LucideIcons.minus, enabled: value - step >= min, primary: false,
            label: 'Decrease $label', onTap: () => onChanged(value - step)),
        SizedBox(
          width: 52,
          child: Text('$value', textAlign: TextAlign.center, style: AppText.numberL),
        ),
        _StepButton(LucideIcons.plus, enabled: value + step <= max, primary: true,
            label: 'Increase $label', onTap: () => onChanged(value + step)),
      ]),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton(this.icon, {required this.enabled, required this.primary, required this.onTap, required this.label});
  final IconData icon;
  final bool enabled, primary;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
        label: label,
        button: true,
        child: Material(
          color: primary && enabled ? AppColors.brand : AppColors.raised,
          borderRadius: BorderRadius.circular(Radii.md),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onTap : null,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(icon, size: 20,
                  color: !enabled
                      ? AppColors.textTertiary
                      : primary
                          ? AppColors.onBrand
                          : AppColors.textPrimary),
            ),
          ),
        ),
      );
}

/// Figma `Toggle Row`.
class ToggleRow extends StatelessWidget {
  const ToggleRow({super.key, required this.title, required this.description, required this.value, required this.onChanged});
  final String title, description;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(Radii.lg)),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: AppText.headingS),
              const SizedBox(height: 2),
              Text(description, style: AppText.caption.tertiary),
            ]),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppColors.brand,
            activeThumbColor: AppColors.onBrand,
            inactiveTrackColor: AppColors.overlay,
            inactiveThumbColor: AppColors.textTertiary,
            trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
          ),
        ]),
      );
}

/// Figma `Sport Tile`.
class SportTile extends StatelessWidget {
  const SportTile({super.key, required this.sport, required this.selected, required this.onTap});
  final String sport;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.brand : AppColors.textPrimary;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.brandSoft : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.lg),
          side: BorderSide(color: selected ? AppColors.brand : Colors.transparent, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 88,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SportIcon(sport, color: fg),
                const SizedBox(height: 8),
                Text(sport, style: AppText.headingS.c(fg)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma `Wizard Progress` — "STEP n OF 4 · Title" + 4 bars.
class WizardProgress extends StatelessWidget {
  const WizardProgress({super.key, required this.step, required this.title, this.total = 4});
  final int step, total;
  final String title;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(TextSpan(children: [
            TextSpan(text: 'STEP $step OF $total  ', style: AppText.overline.brand),
            TextSpan(text: title.toUpperCase(), style: AppText.overline.secondary),
          ])),
          const SizedBox(height: 8),
          Row(children: [
            for (var i = 1; i <= total; i++) ...[
              if (i > 1) const SizedBox(width: 6),
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  height: 4,
                  decoration: BoxDecoration(
                    color: i <= step ? AppColors.brand : AppColors.raised,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ]),
        ],
      );
}

/// Section label used inside the Create forms ("When", "Guests").
class FieldGroupTitle extends StatelessWidget {
  const FieldGroupTitle(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text, style: AppText.headingS),
      );
}

/// Radio-style option card ("How players join").
class OptionCard extends StatelessWidget {
  const OptionCard({super.key, required this.title, required this.body, required this.selected, this.onTap, this.disabled = false});
  final String title, body;
  final bool selected, disabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final titleColor = disabled ? AppColors.textTertiary : AppColors.textPrimary;
    return Semantics(
      selected: selected,
      button: true,
      enabled: !disabled,
      child: Material(
        color: selected ? AppColors.brandSoft : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.lg),
          side: BorderSide(color: selected ? AppColors.brand : Colors.transparent, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: disabled ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                margin: const EdgeInsets.only(top: 2),
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.brand : null,
                  border: selected ? null : Border.all(color: AppColors.borderStrong, width: 2),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: AppText.headingS.c(titleColor)),
                  const SizedBox(height: 4),
                  Text(body, style: AppText.caption.c(disabled ? AppColors.textTertiary : AppColors.textSecondary)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Small dashed-border "Proposed" pill.
class ProposedTag extends StatelessWidget {
  const ProposedTag(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.warningSoft,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.warning.withValues(alpha: 0.6)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(LucideIcons.info, size: 14, color: AppColors.warning),
          const SizedBox(width: 6),
          Text(text, style: AppText.caption.c(AppColors.warning)),
        ]),
      );
}

/// Inline error message row.
class InlineError extends StatelessWidget {
  const InlineError(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(LucideIcons.circleAlert, size: 14, color: AppColors.danger),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: AppText.caption.c(AppColors.danger))),
      ]);
}
