import 'package:jplayer/main.dart';

const _project = 'https://github.com/arbeck03/Rondo';

String jellyboxUserAgent() {
  try {
    return 'Rondo/${appInfo.version} ($_project)';
  } on Object {
    return 'Rondo ($_project)';
  }
}
