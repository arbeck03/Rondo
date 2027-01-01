import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "RondoPlatform") {
      registerPlatformChannels(messenger: registrar.messenger())
    }
  }

  private func registerPlatformChannels(messenger: FlutterBinaryMessenger) {
    let storageChannel = FlutterMethodChannel(
      name: "org.arbeck03.rondo/phone_storage",
      binaryMessenger: messenger
    )
    storageChannel.setMethodCallHandler { call, result in
      guard call.method == "room" else {
        result(FlutterMethodNotImplemented)
        return
      }
      result(Self.storageRoom())
    }

    let deviceChannel = FlutterMethodChannel(
      name: "org.arbeck03.rondo/device",
      binaryMessenger: messenger
    )
    deviceChannel.setMethodCallHandler { call, result in
      guard call.method == "name" else {
        result(FlutterMethodNotImplemented)
        return
      }
      result(UIDevice.current.name)
    }
  }

  private static func storageRoom() -> [String: Int64]? {
    let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
      ?? URL(fileURLWithPath: NSHomeDirectory())
    guard let values = try? url.resourceValues(forKeys: [
      .volumeAvailableCapacityForImportantUsageKey,
      .volumeAvailableCapacityKey,
      .volumeTotalCapacityKey,
    ]) else {
      return nil
    }
    let free: Int64? = values.volumeAvailableCapacityForImportantUsage
      ?? values.volumeAvailableCapacity.map(Int64.init)
    guard let freeBytes = free, let totalBytes = values.volumeTotalCapacity else {
      return nil
    }
    return [
      "free": freeBytes,
      "total": Int64(totalBytes),
    ]
  }
}
