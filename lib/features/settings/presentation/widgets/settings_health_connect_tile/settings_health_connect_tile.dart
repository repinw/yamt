import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/health/application/health_connection_controller.dart';
import 'package:yamt/features/health/application/health_steps_controller.dart';
import 'package:yamt/features/health/domain/health_connection_models.dart';
import 'package:yamt/features/settings/presentation/pages/settings_page_keys.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_tiles/settings_tiles.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Health Connect/Apple Health settings row.
class SettingsHealthConnectTile extends ConsumerWidget {
  /// Creates the health connection settings row.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final statusAsync = ref.watch(healthConnectionControllerProvider);
    final status = statusAsync.asData?.value;
    final readsSteps = ref.watch(healthStepsControllerProvider);
    final accessState = status?.accessState;
    final isUnsupported = accessState == HealthDataAccessState.unsupported;
    final showsInstall = accessState == HealthDataAccessState.installRequired;
    final showsConnect =
        status == null ||
        accessState == HealthDataAccessState.permissionRequired ||
        accessState == HealthDataAccessState.historyRequired;
    final needsHistoryOnly = status?.needsHistoryOnly ?? false;
    final shouldOpenPermissionSettings =
        showsConnect && status?.errorMessage != null;
    final shouldOpenAppPermissionSettings =
        status?.errorMessage == healthActivityRecognitionPermissionErrorMessage;

    return SettingsTile(
      key: SettingsPageKeys.healthConnectTile,
      icon: isUnsupported
          ? Icons.block_rounded
          : showsInstall
          ? Icons.download_for_offline_rounded
          : showsConnect
          ? Icons.favorite_border_rounded
          : Icons.monitor_heart_rounded,
      title: _tileTitle(l10n, status),
      subtitle: isUnsupported
          ? l10n.healthUnsupportedHint
          : showsInstall
          ? l10n.settingsHealthInstallSubtitle
          : showsConnect
          ? needsHistoryOnly
                ? l10n.settingsHealthHistorySubtitle
                : _connectSubtitle(l10n, status)
          : readsSteps
          ? l10n.settingsHealthConnectedStepsSubtitle
          : l10n.settingsHealthConnectedSubtitle,
      status: isUnsupported || showsInstall || showsConnect
          ? null
          : const _ConnectedLabel(),
      trailing: statusAsync.isLoading
          ? const SizedBox.square(
              dimension: AppSizes.inlineProgressIndicator,
              child: CircularProgressIndicator(
                strokeWidth: AppSizes.progressStrokeWidth,
              ),
            )
          : null,
      enabled: !statusAsync.isLoading && !isUnsupported,
      onTap: statusAsync.isLoading || isUnsupported
          ? null
          : showsInstall
          ? () => _installHealthConnect(ref)
          : showsConnect
          ? shouldOpenPermissionSettings
                ? shouldOpenAppPermissionSettings
                      ? () => unawaited(
                          ref
                              .read(healthConnectionControllerProvider.notifier)
                              .openAppPermissionSettings(),
                        )
                      : () => unawaited(
                          ref
                              .read(healthConnectionControllerProvider.notifier)
                              .openHealthPermissionSettings(),
                        )
                : () => _connectHealth(context, ref)
          : () => _confirmDisconnect(context, status, readsSteps: readsSteps),
    );
  }

  Future<void> _connectHealth(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = ref.read(healthConnectionControllerProvider.notifier);
    final status = await controller.connect();
    if (!context.mounted) {
      return;
    }
    if (_shouldShowConnectFailure(status)) {
      ScaffoldMessenger.of(context).showAppSnackBar(
        l10n.settingsHealthConnectFailed,
        tone: AppSnackBarTone.error,
      );
    }
  }

  Future<void> _installHealthConnect(WidgetRef ref) async {
    final controller = ref.read(healthConnectionControllerProvider.notifier);
    await controller.installHealthConnect();
  }

  Future<void> _confirmDisconnect(
    BuildContext context,
    HealthConnectionStatus? status, {
    required bool readsSteps,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          scrollable: true,
          title: Text(l10n.settingsHealthDisconnectDialogTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              Text(_disconnectDialogBody(l10n, status)),
              // Disconnecting turns the steps off, and connecting again
              // leaves them off.
              if (readsSteps)
                Text(
                  l10n.settingsHealthDisconnectStepsNote(
                    l10n.settingsStepsTitle,
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.inventoryReceiptReviewCancelAction),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.settingsHealthDisconnectAction),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) {
      return;
    }

    final container = ProviderScope.containerOf(context, listen: false);
    final controller = container.read(
      healthConnectionControllerProvider.notifier,
    );
    final result = await controller.disconnect();
    if (!context.mounted) {
      return;
    }
    final nextStatus = container
        .read(healthConnectionControllerProvider)
        .asData
        ?.value;
    final (message, tone) = _disconnectMessage(l10n, result, nextStatus);
    ScaffoldMessenger.of(context).showAppSnackBar(message, tone: tone);
  }

  bool _shouldShowConnectFailure(HealthConnectionStatus status) {
    return status.errorMessage != null ||
        status.accessState == HealthDataAccessState.permissionRequired ||
        status.accessState == HealthDataAccessState.historyRequired ||
        status.accessState == HealthDataAccessState.installRequired ||
        status.accessState == HealthDataAccessState.unsupported;
  }

  (String, AppSnackBarTone) _disconnectMessage(
    AppLocalizations l10n,
    HealthDisconnectResult result,
    HealthConnectionStatus? status,
  ) {
    return switch (result) {
      HealthDisconnectResult.disconnected => (
        switch (status?.platform) {
          HealthPlatform.ios => l10n.settingsAppleHealthDisconnectSuccess,
          _ => l10n.settingsHealthDisconnectSuccess,
        },
        AppSnackBarTone.success,
      ),
      HealthDisconnectResult.openedSettings => (
        l10n.settingsHealthDisconnectOpenedSettings,
        AppSnackBarTone.info,
      ),
      HealthDisconnectResult.unsupported =>
        status?.errorMessage != null
            ? (l10n.settingsHealthDisconnectFailed, AppSnackBarTone.error)
            : (l10n.healthUnsupportedHint, AppSnackBarTone.info),
    };
  }

  String _tileTitle(AppLocalizations l10n, HealthConnectionStatus? status) {
    return switch (status?.platform) {
      HealthPlatform.ios => l10n.settingsAppleHealthTitle,
      _ => l10n.settingsHealthConnectPlatformTitle,
    };
  }

  String _connectSubtitle(
    AppLocalizations l10n,
    HealthConnectionStatus? status,
  ) {
    return switch (status?.platform) {
      HealthPlatform.ios => l10n.settingsAppleHealthConnectSubtitle,
      _ => l10n.settingsHealthConnectSubtitle,
    };
  }

  String _disconnectDialogBody(
    AppLocalizations l10n,
    HealthConnectionStatus? status,
  ) {
    return switch (status?.platform) {
      HealthPlatform.ios => l10n.settingsAppleHealthDisconnectDialogBody,
      _ => l10n.settingsHealthDisconnectDialogBody,
    };
  }
}

/// "Verbunden" with a check mark.
class _ConnectedLabel extends StatelessWidget {
  const new() : super(key: SettingsPageKeys.healthConnected);

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.secondary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.check_rounded, color: color, size: AppSizes.iconSmall),
        const SizedBox(width: AppSpacing.xxs),
        Flexible(
          child: Text(
            AppLocalizations.of(context)!.settingsHealthConnectedLabel,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
