import 'package:flutter/material.dart';

import '../strings.dart';
import '../theme.dart';

/// A timetable code (letters, digits) or a full http(s) link.
bool isValidSource(String s) =>
    RegExp(r'^(https?://\S+|[A-Za-z0-9_\-]+)$').hasMatch(s);

/// The dialog owns its text controller, so the controller is only disposed
/// once the dialog has fully left the screen.
class SourceDialog extends StatefulWidget {
  final String initial;
  const SourceDialog({super.key, required this.initial});

  @override
  State<SourceDialog> createState() => _SourceDialogState();
}

class _SourceDialogState extends State<SourceDialog> {
  late final TextEditingController _controller =
  TextEditingController(text: widget.initial);
  bool _invalid = false;

  void _save() {
    final text = _controller.text.trim();
    if (isValidSource(text)) {
      Navigator.pop(context, text);
    } else {
      setState(() => _invalid = true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cs;
    return Dialog(
      insetPadding: const EdgeInsets.all(Sp.page),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 384),
        child: Padding(
          padding: const EdgeInsets.all(Sp.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(t('enterAdeTitle'),
                        style: T.headlineMd.copyWith(color: c.onSurface)),
                  ),
                  CircleButton(
                    icon: Icons.close,
                    tooltip: t('close'),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: Sp.lg),
              Text(t('calUrlLabel'),
                  style: T.bodySm.copyWith(color: c.onSurfaceVariant)),
              const SizedBox(height: Sp.xs),
              TextField(
                controller: _controller,
                autofocus: true,
                keyboardType: TextInputType.url,
                style: T.bodyMd.copyWith(color: c.onSurface),
                onChanged: (_) {
                  if (_invalid) setState(() => _invalid = false);
                },
                decoration: InputDecoration(
                  errorText: _invalid ? t('errBadLink') : null,
                  hintText: 'https://edtweb.../anonymous_cal.jsp?data=...',
                  hintStyle: T.bodyMd.copyWith(color: c.outline),
                ),
              ),
              const SizedBox(height: Sp.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      backgroundColor: c.surfaceContainer,
                      foregroundColor: c.onSurface,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                          horizontal: Sp.lg, vertical: Sp.md),
                      textStyle: T.labelLg,
                    ),
                    child: Text(t('cancel')),
                  ),
                  const SizedBox(width: Sp.sm),
                  Flexible(
                    child: PrimaryButton(
                      label: t('saveSync'),
                      expand: false,
                      onPressed: _save,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
