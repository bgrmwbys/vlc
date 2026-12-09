# Test APK builds

- `android-build`: VLC for Android with the fix from `audiotrack-resume-timing`.
- `android-build-diag`: same, plus the diagnostic logging commit from
  `audiotrack-diag` (lines starting with `atdiag` in the debug log).
  Not for upstream.

APKs are debug-signed with `debug.keystore` (throwaway key, package
`org.videolan.vlc.debug`) and kept 30 days on each run's page.
