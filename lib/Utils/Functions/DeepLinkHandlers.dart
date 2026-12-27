import 'dart:async';

import 'package:collection/collection.dart';
import 'package:dartotsu_extension_bridge/ExtensionManager.dart';
import 'package:flutter/widgets.dart';

import '../../Core/Services/MediaServiceController.dart';
import '../../Screen/Extension/CsRepoUrl.dart';
import '../../Screen/Social/SocialNavigation.dart';
import '../../Widgets/Components/AlertDialogBuilder.dart';
import 'SnackBar.dart';
import '../../Core/State/State.dart';
import '../../Core/ThemeManager/LanguageSwitcher.dart';

const appSchemes = {'dartotsu'};

abstract class DeepLinkHandler {
  bool matches(Uri uri);

  Future<void> handle(BuildContext context, Uri uri);
}

class ExtensionRepoLinks extends DeepLinkHandler {
  /// CloudStream install links come as `cloudstreamrepo://<repo-url>` or
  /// `https://cs.repo/<repo-url>` — never with an `add-repo` host.
  static bool _isCloudStreamLink(Uri uri) {
    final scheme = uri.scheme.toLowerCase();
    return scheme == 'cloudstreamrepo' ||
        ((scheme == 'http' || scheme == 'https') &&
            uri.host.toLowerCase() == 'cs.repo');
  }

  @override
  bool matches(Uri uri) {
    final managers = find<ExtensionManager>().managers;
    if (_isCloudStreamLink(uri)) {
      // These links used to be silently dropped even though the bridge has
      // a manager that handles the scheme: this handler required
      // host == 'add-repo', which cloudstreamrepo/cs.repo links never have.
      return managers.any(
        (m) =>
            m.schemes.contains('cloudstreamrepo') ||
            m.id.startsWith('cloudstream'),
      );
    }
    return uri.host == 'add-repo' &&
        managers.any((m) => m.schemes.contains(uri.scheme.toLowerCase()));
  }

  @override
  Future<void> handle(BuildContext context, Uri uri) async {
    final managers = find<ExtensionManager>().managers;
    var link = uri;
    var target = uri.queryParameters['url'] ?? uri.toString();
    if (_isCloudStreamLink(uri)) {
      // Resolve shortcodes/wrappers to the real https URL first (a bare
      // `cloudstreamrepo://megarepo` would otherwise become
      // https://megarepo in the bridge handler), then hand the bridge a
      // plain cloudstreamrepo:// link it already knows how to add.
      final resolved = await CsRepoUrl.resolve(uri.toString());
      if (resolved == null || resolved.isEmpty) {
        snackString(getString.shortcodeNotFound(uri.toString()));
        return;
      }
      target = resolved;
      link = Uri.parse(
        'cloudstreamrepo://${resolved.replaceFirst(RegExp(r'^https?://'), '')}',
      );
    }
    final handler = _isCloudStreamLink(uri)
        ? managers.firstWhere(
            (m) => m.schemes.contains('cloudstreamrepo'),
            orElse: () =>
                managers.firstWhere((m) => m.id.startsWith('cloudstream')),
          )
        : managers.firstWhere(
            (m) => m.schemes.contains(uri.scheme.toLowerCase()),
          );
    final accepted = await AlertDialogBuilder(context)
        .setTitle(getString.addRepository)
        .setMessage(getString.repoLinkConfirm(target))
        .confirm(getString.addRepository, getString.cancel);
    if (!accepted) return;
    handler.handleSchemes(link);
    snackString(getString.repoLinksAdded);
  }
}

class ServiceLinks extends DeepLinkHandler {
  static MediaService? serviceFor(Uri uri) {
    final services = find<MediaServiceController>().services;
    final scheme = uri.scheme.toLowerCase();
    final host = uri.host.toLowerCase();
    return services.firstWhereOrNull(
      (s) =>
          (appSchemes.contains(scheme) && host == s.id) ||
          s.linkSchemes.contains(scheme) ||
          ((scheme == 'http' || scheme == 'https') &&
              s.linkHosts.contains(host)),
    );
  }

  @override
  bool matches(Uri uri) => serviceFor(uri)?.parseUri(uri) != null;

  @override
  Future<void> handle(BuildContext context, Uri uri) async {
    final service = serviceFor(uri)!;
    await service.ready();
    if (!context.mounted) return;
    return openAppLink(
      context,
      service,
      uri.toString(),
      link: service.parseUri(uri),
    );
  }
}
