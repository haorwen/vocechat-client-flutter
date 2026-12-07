import AuthenticationServices
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    let imageConversionRegistrar = self.registrar(forPlugin: "VoceChatImageConversion")!
    let channel = FlutterMethodChannel(
      name: "vocechat/image_conversion", binaryMessenger: imageConversionRegistrar.messenger())
    channel.setMethodCallHandler { call, result in
      guard call.method == "heifToJpeg" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let bytes = call.arguments as? FlutterStandardTypedData else {
        result(FlutterError(code: "invalid_image", message: "Missing photo data", details: nil))
        return
      }
      DispatchQueue.global(qos: .userInitiated).async {
        let jpeg = autoreleasepool { PhotoConversion.jpeg(from: bytes.data) }
        DispatchQueue.main.async {
          if let jpeg = jpeg {
            result(FlutterStandardTypedData(bytes: jpeg))
          } else {
            result(FlutterError(code: "image_conversion_failed",
              message: "Could not convert the photo to JPEG", details: nil))
          }
        }
      }
    }
    if #available(iOS 16.0, *) {
      let passkeyRegistrar = self.registrar(forPlugin: "VoceChatPasskeys")!
      let passkeys = IOSPasskeyBridge(window: { [weak self] in self?.window })
      FlutterMethodChannel(name: "vocechat/passkey", binaryMessenger: passkeyRegistrar.messenger())
        .setMethodCallHandler(passkeys.handle)
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

enum PhotoConversion {
  static func jpeg(from data: Data) -> Data? {
    guard let image = UIImage(data: data) else { return nil }
    // Draw to bake in EXIF orientation, flatten transparency, and use a
    // standard dynamic range image readable by non-Apple decoders.
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = true
    format.preferredRange = .standard
    let normalized = UIGraphicsImageRenderer(size: image.size, format: format).image { context in
      UIColor.white.setFill()
      context.fill(CGRect(origin: .zero, size: image.size))
      image.draw(in: CGRect(origin: .zero, size: image.size))
    }
    return normalized.jpegData(compressionQuality: 0.9)
  }
}


@available(iOS 16.0, *)
private final class IOSPasskeyBridge: NSObject,
    ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
  private let window: () -> UIWindow?
  private var anchor: UIWindow?
  private var controller: ASAuthorizationController?
  private var pending: FlutterResult?

  init(window: @escaping () -> UIWindow?) {
    self.window = window
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    if call.method == "isAvailable" {
      result(true)
      return
    }
    guard call.method == "register" || call.method == "authenticate" else {
      result(FlutterMethodNotImplemented)
      return
    }
    guard pending == nil else {
      result(FlutterError(code: "busy", message: nil, details: nil))
      return
    }
    guard let publicKey = call.arguments as? [String: Any],
          let challenge = Self.decode(publicKey["challenge"]),
          let anchor = window() else {
      result(FlutterError(code: "invalid_options", message: nil, details: nil))
      return
    }

    let request: ASAuthorizationRequest
    if call.method == "register" {
      guard let relyingParty = publicKey["rp"] as? [String: Any],
            let rpID = relyingParty["id"] as? String,
            let user = publicKey["user"] as? [String: Any],
            let userID = Self.decode(user["id"]),
            let name = user["name"] as? String else {
        result(FlutterError(code: "invalid_options", message: nil, details: nil))
        return
      }
      let provider = ASAuthorizationPlatformPublicKeyCredentialProvider(
        relyingPartyIdentifier: rpID)
      let registration = provider.createCredentialRegistrationRequest(
        challenge: challenge, name: name, userID: userID)
      if #available(iOS 17.4, *) {
        registration.excludedCredentials = Self.descriptors(publicKey["excludeCredentials"])
      }
      request = registration
    } else {
      guard let rpID = publicKey["rpId"] as? String else {
        result(FlutterError(code: "invalid_options", message: nil, details: nil))
        return
      }
      let provider = ASAuthorizationPlatformPublicKeyCredentialProvider(
        relyingPartyIdentifier: rpID)
      let assertion = provider.createCredentialAssertionRequest(challenge: challenge)
      assertion.allowedCredentials = Self.descriptors(publicKey["allowCredentials"])
      request = assertion
    }

    self.anchor = anchor
    pending = result
    let controller = ASAuthorizationController(authorizationRequests: [request])
    self.controller = controller
    controller.delegate = self
    controller.presentationContextProvider = self
    controller.performRequests()
  }

  func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
    anchor!
  }

  func authorizationController(
    controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization
  ) {
    switch authorization.credential {
    case let registration as ASAuthorizationPlatformPublicKeyCredentialRegistration:
      guard let attestation = registration.rawAttestationObject else {
        finish(FlutterError(code: "missing_attestation", message: nil, details: nil))
        return
      }
      finish(Self.credential(registration.credentialID, response: [
        "clientDataJSON": Self.encode(registration.rawClientDataJSON),
        "attestationObject": Self.encode(attestation),
      ]))
    case let assertion as ASAuthorizationPlatformPublicKeyCredentialAssertion:
      finish(Self.credential(assertion.credentialID, response: [
        "clientDataJSON": Self.encode(assertion.rawClientDataJSON),
        "authenticatorData": Self.encode(assertion.rawAuthenticatorData),
        "signature": Self.encode(assertion.signature),
        "userHandle": Self.encode(assertion.userID),
      ]))
    default:
      finish(FlutterError(code: "invalid_credential", message: nil, details: nil))
    }
  }

  func authorizationController(
    controller: ASAuthorizationController, didCompleteWithError error: Error
  ) {
    let code = (error as? ASAuthorizationError)?.code
    finish(FlutterError(
      code: code == .canceled ? "cancelled" : "authorization_failed",
      message: nil, details: nil))
  }

  private func finish(_ value: Any) {
    let result = pending
    pending = nil
    controller = nil
    anchor = nil
    result?(value)
  }

  private static func credential(_ id: Data, response: [String: String]) -> [String: Any] {
    let encoded = encode(id)
    return [
      "id": encoded,
      "rawId": encoded,
      "type": "public-key",
      "response": response,
      "clientExtensionResults": [String: Any](),
    ]
  }

  private static func descriptors(_ raw: Any?) -> [ASAuthorizationPlatformPublicKeyCredentialDescriptor] {
    let entries = raw as? [[String: Any]] ?? []
    return entries.compactMap { entry in
      decode(entry["id"]).map { ASAuthorizationPlatformPublicKeyCredentialDescriptor(credentialID: $0) }
    }
  }

  private static func decode(_ raw: Any?) -> Data? {
    guard let encoded = raw as? String else { return nil }
    let base64 = encoded.replacingOccurrences(of: "-", with: "+")
      .replacingOccurrences(of: "_", with: "/")
    let padding = (4 - base64.count % 4) % 4
    return Data(base64Encoded: base64 + String(repeating: "=", count: padding))
  }

  private static func encode(_ bytes: Data) -> String {
    bytes.base64EncodedString().replacingOccurrences(of: "+", with: "-")
      .replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "=", with: "")
  }
}
