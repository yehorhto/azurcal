import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../strings.dart';
import '../theme.dart';
import '../update_service.dart';

/// Asks the user to update. "Update" opens the release page in the browser,
/// "Later" just closes (we ask again tomorrow), "Skip" hides this version.
Future<void> showUpdateDialog(BuildContext context, UpdateInfo info) {
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      final c = ctx.cs;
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
                Text(t('updateTitle'),
                    style: T.headlineMd.copyWith(color: c.onSurface)),
                const SizedBox(height: Sp.sm),
                Text(updateMessage(info.version, info.current),
                    style: T.bodyMd.copyWith(color: c.onSurfaceVariant)),
                if (info.notes.isNotEmpty) ...[
                  const SizedBox(height: Sp.lg),
                  Text(t('updateNotes'),
                      style: T.labelLg.copyWith(color: c.onSurface)),
                  const SizedBox(height: Sp.xs),
                  Flexible(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(Sp.md),
                      decoration: BoxDecoration(
                        color: c.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(Rd.md),
                      ),
                      child: SingleChildScrollView(
                        child: Text(info.notes,
                            style: T.bodySm.copyWith(color: c.onSurface)),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: Sp.xl),
                PrimaryButton(
                  label: t('updateNow'),
                  icon: Icons.system_update,
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await launchUrl(Uri.parse(info.url),
                        mode: LaunchMode.externalApplication);
                  },
                ),
                const SizedBox(height: Sp.sm),
                SecondaryButton(
                  label: t('updateLater'),
                  onPressed: () => Navigator.pop(ctx),
                ),
                const SizedBox(height: Sp.xs),
                Center(
                  child: TextButton(
                    onPressed: () {
                      skipVersion(info.version);
                      Navigator.pop(ctx);
                    },
                    child: Text(t('updateSkip'),
                        style: T.bodySm.copyWith(color: c.onSurfaceVariant)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
