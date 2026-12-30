import 'package:gallery/app/services/app_update_service.dart';
import 'package:gallery/views/components/common/action_mixins/feedback.dart';
import 'package:gallery/views/components/common/extensions/build_context.dart';
import 'package:gallery/views/components/dialogs/app_dialog.dart';
import 'package:gallery/views/layouts/main_layout.dart';
import 'package:material_ui/material_ui.dart';

class _UpdateFeedback with FeedbackMixin;

/// Checks Firebase Remote Config for a newer version and tells the user the result.
/// Used by the "Check for updates" item of the 3-dot menus.
Future<void> checkForAppUpdate(BuildContext context) async {
  final feedback = _UpdateFeedback();
  final l10n = context.l10n;

  feedback.showFeedback(context, FeedbackType.info, l10n.checkUpdateChecking);

  final result = await AppUpdateService.checkForUpdate();

  if (!context.mounted) {
    return;
  }
  feedback.dismissFeedback(context);

  if (result.status == AppUpdateStatus.failed) {
    feedback.showFeedback(context, FeedbackType.warn, l10n.checkUpdateFailed);
    return;
  }

  if (result.status == AppUpdateStatus.upToDate) {
    feedback.showFeedback(context, FeedbackType.info, l10n.checkUpdateLatest(result.currentVersion));
    return;
  }

  final shouldDownload = await showGalleryDialog<bool>(
    context: context,
    builder: (context) => GalleryDialog(
      title: l10n.checkUpdateAvailableTitle,
      content: Text(l10n.checkUpdateAvailableMessage(result.latestVersion, result.currentVersion)),
      actions: [
        CancelButton<bool>(text: l10n.checkUpdateLaterButton, result: false),
        OkButton<bool>(text: l10n.checkUpdateDownloadButton, result: true),
      ],
    ),
    routeSettings: const RouteSettings(name: '/dialog/app_update'),
  );

  if (shouldDownload != true) {
    return;
  }

  if (result.downloadUrl.isEmpty) {
    if (context.mounted) {
      feedback.showFeedback(context, FeedbackType.warn, l10n.checkUpdateNoLink);
    }
    return;
  }

  await GalleryApp.launchUrl(result.downloadUrl);
}
