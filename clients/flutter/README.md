# Nez Windows Desktop Client

The Flutter client provides Nez's Windows orb and companion chat panel. It communicates with the local Python API at `127.0.0.1:8765` and starts the backend when it is not already healthy. The Windows Job Object manages the backend process started by this client.

Run these commands from `clients/flutter`:

```shell
flutter run -d windows
dart format lib test
flutter analyze
flutter test
flutter build windows
```

The current orb/panel layout has known horizontal and vertical overflows. The orb is not an active-listening interface; push-to-talk, wake-word listening, ASR and TTS are not implemented. See the [development progress log](../../docs/Development-Progress-Log.md) for verified status and the finalized voice roadmap.
