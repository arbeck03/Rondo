import 'package:jplayer/main.dart';
import 'package:jplayer/src/config/app_identity.dart';

String rondoUserAgent() {
  const project = AppIdentity.projectUrl;
  try {
    return '${AppIdentity.name}/${appInfo.version} ($project)';
  } on Object {
    return '${AppIdentity.name} ($project)';
  }
}
