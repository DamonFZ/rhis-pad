import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_theme.dart';
import 'demo_mode_controller.dart';

Future<void> showPinUnlockDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const PinUnlockDialog(),
  );
}

class PinUnlockDialog extends ConsumerStatefulWidget {
  const PinUnlockDialog({super.key});

  @override
  ConsumerState<PinUnlockDialog> createState() => _PinUnlockDialogState();
}

class _PinUnlockDialogState extends ConsumerState<PinUnlockDialog> {
  String _pin = '';
  String? _errorText;
  bool _isChecking = false;

  void _input(String digit) {
    if (_pin.length >= 4 || _isChecking) {
      return;
    }
    setState(() {
      _pin += digit;
      _errorText = null;
    });
    HapticFeedback.selectionClick();
    if (_pin.length == 4) {
      _verify();
    }
  }

  void _delete() {
    if (_pin.isEmpty) {
      return;
    }
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _errorText = null;
    });
  }

  void _verify() {
    setState(() => _isChecking = true);
    final unlocked = ref.read(demoModeControllerProvider.notifier).unlock(_pin);
    if (unlocked) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _isChecking = false;
      _pin = '';
      _errorText = 'PIN 码错误，请重新输入';
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewHeight = MediaQuery.sizeOf(context).height;
    // 横屏或矮屏手机压缩数字键盘，确保 0–9、删除、清空都可点按。
    final compact = viewHeight < 580;
    final keyHeight = compact ? 42.0 : 52.0;
    final keyFontSize = compact ? 18.0 : 20.0;
    final rowSpacing = compact ? 6.0 : 10.0;
    final outerPadding = compact ? 18.0 : 26.0;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(22, outerPadding, 22, outerPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Icon(Icons.lock_outline, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '退出客户演示模式',
                        style: Theme.of(context).textTheme.titleLarge,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      tooltip: '取消',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  '请输入 4 位门店管理 PIN 码',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                  ),
                ),
                SizedBox(height: compact ? 14 : 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(4, (index) {
                    final filled = index < _pin.length;
                    return Container(
                      width: compact ? 46 : 54,
                      height: compact ? 50 : 58,
                      margin: EdgeInsets.symmetric(horizontal: compact ? 5 : 7),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _errorText == null
                              ? (filled ? AppColors.primary : AppColors.outline)
                              : AppColors.danger,
                          width: filled ? 1.8 : 1,
                        ),
                      ),
                      child: filled
                          ? Container(
                              width: 14,
                              height: 14,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            )
                          : null,
                    );
                  }),
                ),
                if (_errorText != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _errorText!,
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontSize: 14,
                    ),
                  ),
                ],
                SizedBox(height: compact ? 12 : 18),
                for (final row in const [
                  ['1', '2', '3'],
                  ['4', '5', '6'],
                  ['7', '8', '9'],
                ])
                  Padding(
                    padding: EdgeInsets.only(bottom: rowSpacing),
                    child: Row(
                      children: [
                        for (final digit in row)
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: compact ? 4 : 6,
                              ),
                              child: _PinKey(
                                label: digit,
                                height: keyHeight,
                                fontSize: keyFontSize,
                                onPressed: () => _input(digit),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: compact ? 4 : 6,
                        ),
                        child: _PinKey(
                          label: '清空',
                          height: keyHeight,
                          fontSize: keyFontSize,
                          onPressed: () => setState(() {
                            _pin = '';
                            _errorText = null;
                          }),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: compact ? 4 : 6,
                        ),
                        child: _PinKey(
                          label: '0',
                          height: keyHeight,
                          fontSize: keyFontSize,
                          onPressed: () => _input('0'),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: compact ? 4 : 6,
                        ),
                        child: _PinKey(
                          label: '删除',
                          icon: Icons.backspace_outlined,
                          height: keyHeight,
                          fontSize: keyFontSize,
                          onPressed: _delete,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PinKey extends StatelessWidget {
  const _PinKey({
    required this.label,
    required this.onPressed,
    required this.height,
    required this.fontSize,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final double height;
  final double fontSize;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: Size(64, height),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          textStyle: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w600),
        ),
        child: icon == null
            ? Text(label)
            : Icon(icon, size: 22, semanticLabel: label),
      ),
    );
  }
}
