import Flutter
import UIKit

#if canImport(Translation)
import SwiftUI
import Translation
#endif

/// On-device place-name translation for iPhone.
///
/// Google ML Kit's translator crashes the app on current iOS versions, so
/// place names go through Apple's Translation framework instead. Tafsir stays
/// on its own path and is not translated here.
///
/// Channel: `com.themuslimman.seerah/place_translation`
final class PlaceTranslationPlugin: NSObject, FlutterPlugin {
  static let channelName = "com.themuslimman.seerah/place_translation"

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: channelName,
      binaryMessenger: registrar.messenger()
    )
    let instance = PlaceTranslationPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "translate" else {
      result(FlutterMethodNotImplemented)
      return
    }
    let args = call.arguments as? [String: Any]
    let text = (args?["text"] as? String) ?? ""
    let language = (args?["language"] as? String) ?? ""
    if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
      || language.isEmpty
      || language == "en"
    {
      result(text)
      return
    }

    #if canImport(Translation)
    if #available(iOS 18.0, *) {
      Task { @MainActor in
        let translated = await Self.translate(text: text, languageCode: language)
        result(translated)
      }
      return
    }
    #endif
    result(text)
  }

  #if canImport(Translation)
  @available(iOS 18.0, *)
  @MainActor
  private static func translate(text: String, languageCode: String) async -> String {
    let source = Locale.Language(identifier: "en")
    let target = language(for: languageCode)
    let availability = LanguageAvailability()
    let status = await availability.status(from: source, to: target)
    switch status {
    case .unsupported:
      return text
    case .installed:
      return await translateInstalled(text: text, source: source, target: target) ?? text
    case .supported:
      return await translateWithDownload(text: text, source: source, target: target) ?? text
    @unknown default:
      return text
    }
  }

  @available(iOS 18.0, *)
  private static func language(for code: String) -> Locale.Language {
    // The app's Chinese pack is Simplified Chinese.
    if code == "zh" {
      return Locale.Language(identifier: "zh-Hans")
    }
    return Locale.Language(identifier: code)
  }

  @available(iOS 18.0, *)
  private static func translateInstalled(
    text: String,
    source: Locale.Language,
    target: Locale.Language
  ) async -> String? {
    do {
      let session = TranslationSession(installedSource: source, target: target)
      let response = try await session.translate(text)
      let out = response.targetText.trimmingCharacters(in: .whitespacesAndNewlines)
      return out.isEmpty ? nil : out
    } catch {
      return nil
    }
  }

  /// Languages Apple can translate, but that are not on the phone yet.
  /// The system sheet asks before downloading them.
  @available(iOS 18.0, *)
  @MainActor
  private static func translateWithDownload(
    text: String,
    source: Locale.Language,
    target: Locale.Language
  ) async -> String? {
    guard let root = keyWindowRoot() else { return nil }
    let presenter = root.presentedViewController ?? root
    if presenter.presentedViewController != nil { return nil }
    return await withCheckedContinuation { continuation in
      let gate = PlaceTranslationGate()
      let host = PlaceTranslationHost(
        text: text,
        source: source,
        target: target,
        gate: gate
      ) { translated in
        guard gate.finish() else { return }
        presenter.dismiss(animated: false) {
          let out = translated.trimmingCharacters(in: .whitespacesAndNewlines)
          continuation.resume(returning: out.isEmpty ? nil : out)
        }
      }
      let controller = UIHostingController(rootView: host)
      controller.view.backgroundColor = .clear
      controller.modalPresentationStyle = .overFullScreen
      presenter.present(controller, animated: false)
    }
  }

  @MainActor
  private static func keyWindowRoot() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let window = scenes.flatMap(\.windows).first { $0.isKeyWindow } ?? scenes.flatMap(\.windows).first
    return window?.rootViewController
  }
  #endif
}

#if canImport(Translation)
/// Shared so the translation task can only finish the Flutter call once.
private final class PlaceTranslationGate {
  private var finished = false

  func finish() -> Bool {
    if finished { return false }
    finished = true
    return true
  }
}

@available(iOS 18.0, *)
private struct PlaceTranslationHost: View {
  let text: String
  let source: Locale.Language
  let target: Locale.Language
  let gate: PlaceTranslationGate
  let onDone: (String) -> Void

  var body: some View {
    Color.clear
      .translationTask(source: source, target: target) { session in
        do {
          let response = try await session.translate(text)
          await MainActor.run { onDone(response.targetText) }
        } catch {
          await MainActor.run { onDone(text) }
        }
      }
  }
}
#endif
