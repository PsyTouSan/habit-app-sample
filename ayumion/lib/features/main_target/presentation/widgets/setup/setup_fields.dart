import 'package:ayumion/features/main_target/application/setup_input.dart';
import 'package:ayumion/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

/// 入力中の文字を、画面の状態とエディタの両方に残す。
TextEditingController useBoundController(
  String initial,
  void Function(String value) assign,
) {
  final TextEditingController controller = useTextEditingController(
    text: initial,
  );
  useEffect(() {
    void listener() => assign(controller.text);
    controller.addListener(listener);
    return () => controller.removeListener(listener);
  }, <Object?>[controller]);
  return controller;
}

/// セットアップの入力欄。コントローラか初期値のどちらかを渡す。
class SetupTextField extends StatelessWidget {
  const SetupTextField({
    this.label,
    this.controller,
    this.initialValue,
    this.onChanged,
    this.hint,
    this.helper,
    this.error,
    this.fieldKey,
    this.keyboardType,
    this.maxLines = 1,
    super.key,
  });

  final String? label;
  final TextEditingController? controller;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final String? hint;
  final String? helper;
  final String? error;
  final Key? fieldKey;
  final TextInputType? keyboardType;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: fieldKey,
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      onChanged: onChanged,
      keyboardType: keyboardType,
      maxLines: maxLines,
      textCapitalization: keyboardType == TextInputType.number
          ? TextCapitalization.none
          : TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: error == null ? helper : null,
        errorText: error,
        border: const OutlineInputBorder(),
      ),
    );
  }
}

/// 検証結果を、その欄の下に出す文にする。
String? fieldMessage(AppLocalizations l10n, FieldIssue? issue) {
  return switch (issue) {
    null => null,
    FieldIssue.required => l10n.setupRequired,
    FieldIssue.time => l10n.setupTimeInvalid,
    FieldIssue.date => l10n.setupDateInvalid,
    FieldIssue.atLeastOne => l10n.setupNumberInvalid,
    FieldIssue.atLeastZero => l10n.setupLeadInvalid,
    FieldIssue.range => l10n.setupTimeRangeInvalid,
    FieldIssue.notBeforeToday => l10n.setupDateBeforeToday,
    FieldIssue.belowStreak => l10n.setupGoalBelowStreak,
  };
}
