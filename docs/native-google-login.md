# Google sign-in on Android

Enable Google as a login provider on the VoceChat server and configure its Google OAuth web client ID. The Flutter app reads that public ID from the selected server and sends the SDK’s ID token back to that server to establish a VoceChat session.

In the same Google Cloud project as the web client, register an Android OAuth client for the package name and signing certificate SHA-1 of the distributed app. Register the Play App Signing certificate for Play builds and the appropriate certificate for independently signed releases or debug builds.
