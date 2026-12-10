import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_theme.dart';
import 'demo_mode_controller.dart';

Future<void> showChangePinDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const ChangePinDialog(),
  );
}

class ChangePinDialog extends ConsumerStatefulWidget {
  const ChangePinDialog({super.key});

  @override
  ConsumerState<ChangePinDialog> createState() => _ChangePinDialogState();
}

class _ChangePinDialogState extends ConsumerState<ChangePinDialog> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _errorText;
  bool _isSaving = false;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    final changed = await ref
        .read(demoModeControllerProvider.notifier)
        .changePin(
          currentPin: _currentController.text,
          newPin: _newController.text,
        );

    if (!mounted) {
      return;
    }
    if (!changed) {
      setState(() {
        _isSaving = false;
        _errorText = '当前 PIN 码不正确';
      });
      return;
    }

    Navigator.of(context).pop();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('演示模式 PIN 已更新')));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('修改演示模式 PIN'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PinTextField(controller: _currentController, label: '当前 PIN'),
              const SizedBox(height: 16),
              _PinTextField(controller: _newController, label: '新 PIN（4 位数字）'),
              const SizedBox(height: 16),
              _PinTextField(
                controller: _confirmController,
                label: '确认新 PIN',
                validator: (value) =>
                    value != _newController.text ? '两次输入的新 PIN 不一致' : null,
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _errorText!,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: Text(_isSaving ? '保存中…' : '保存'),
        ),
      ],
    );
  }
}

class _PinTextField extends StatelessWidget {
  const _PinTextField({
    required this.controller,
    required this.label,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      obscureText: true,
      maxLength: 4,
      validator: (value) {
        if (value == null || value.length != 4 || int.tryParse(value) == null) {
          return '请输入 4 位数字 PIN';
        }
        return validator?.call(value);
      },
      decoration: InputDecoration(labelText: label, counterText: ''),
    );
  }
}
