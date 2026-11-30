# iOS passkeys for a self-hosted server

Default builds show **Coming soon** on the login and account screens. For development testing, build with `--dart-define=VOCECHAT_ENABLE_PASSKEYS=true` and configure the iOS associated domain below.

The VoceChat iOS client uses AuthenticationServices to create and use passkeys on iOS 16 and later. The selected server must serve HTTPS and have Passkey enabled in its login settings. The client uses the hostname of the selected API URL as the WebAuthn relying party. Select the same hostname used by your Web client to use credentials already registered there.

For a signed iOS build, enable Associated Domains on the Runner target and on its provisioning profile. Add `webcredentials:chat.example.com` to the target’s Associated Domains, using the server’s exact hostname. Publish this file at `https://chat.example.com/.well-known/apple-app-site-association` without redirecting the request.

```json
{
  "webcredentials": {
    "apps": ["TEAM_ID.BUNDLE_ID"]
  }
}
```

Replace the example identifiers with the Apple team and bundle ID for the build. Rebuild and install the signed app after provisioning. In My Account, add the passkey using the system prompt, then use the Passkey option on the login screen.

The current server verifies WebAuthn credentials against a web HTTPS origin. Android Credential Manager adds an `android:apk-key-hash:` origin to signed credential data. Android native registration and sign-in also require a server that accepts the specific app signing origin for its relying party, plus a Digital Asset Links association for the app and server. Passkeys already registered on the server can be listed or removed from My Account independently of platform support for enrollment.
