/// Limit for building a mobile or tablet UI
const int kTabletBreakpoint = 600;

/// True for the direct-download (Developer ID / notarized DMG) build, set via
/// `--dart-define=JELLYBOX_DIRECT_DOWNLOAD=true` in the macOS DMG workflow.
/// Those builds are not sandboxed; the App Store build leaves this false.
const bool kDirectDownloadBuild = bool.fromEnvironment(
  'JELLYBOX_DIRECT_DOWNLOAD',
);

const bool kSideloadBuild = bool.fromEnvironment('JELLYBOX_SIDELOAD');


const String jellyboxTunnelDomain = 'tunnel.jellybox.app';

const int connectionsPerHost = 6;
