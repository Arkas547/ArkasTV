ARKASTV BRANDING PATCH

This is an overlay patch for the original Flutter source ZIP you uploaded.

1. Extract your original source ZIP into a folder.
2. Extract this patch ZIP INTO that same source folder, allowing files to be overwritten.
3. Read PATCH_DELETE.txt and delete the listed obsolete files from the source folder.
4. Run the normal Flutter build steps from the project's README.

This patch changes the app branding to ArkasTV, replaces the splash logo and wordmark,
updates app icons and native app labels, and keeps technical identifiers/package namespaces
stable where renaming them could break compatibility.

A release APK has not been built here because the Flutter SDK/build toolchain is not
available in this environment.
