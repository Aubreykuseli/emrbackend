This project's pubspec.yaml declares assets/images/ and assets/icons/ as
asset directories, but no image files were present in the zip you sent me.

The app code references these specific files (used for the MUST /
Global Solutions letterhead logos, shown defensively — the app/PDF still
works fine without them, it just omits the logo):
  - assets/images/must.png
  - assets/images/global.png
  - assets/images/auth_background.png

I added this placeholder folder (with this note) just so `flutter pub get`
doesn't fail on a missing directory. Drop your real logo/background PNGs
in here (and delete this note) to get the branding back.
