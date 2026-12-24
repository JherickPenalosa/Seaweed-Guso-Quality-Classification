import 'package:flutter/services.dart';

import '../data/seaweed_data.dart';
import '../models/seaweed_info.dart';

abstract final class WebPaths {
  static const guide = '/seaweed-guide';
  static const tabs = ['/classify', guide, '/history', '/settings'];

  static String detail(SeaweedInfo item) =>
      '$guide/${item.englishName.toLowerCase().replaceAll(' ', '-')}';

  static SeaweedInfo? itemAt(String? path) =>
      SeaweedData.seaweeds.where((item) => detail(item) == path).firstOrNull;

  static int tabAt(String? path) {
    if (itemAt(path) != null) return 1;
    final index = tabs.indexOf(path ?? '');
    return index < 0 ? 0 : index;
  }

  // Sections and tabs change in place without pushing a new Flutter page.
  static void show(String path) {
    SystemNavigator.routeInformationUpdated(
      uri: Uri.parse(path),
      replace: true,
    );
  }
}
