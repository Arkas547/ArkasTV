ArkasTV GitLab APK Build Overlay

This adds a manual GitLab CI job to build a release APK from the Flutter source.

1. Copy .gitlab-ci.yml into the root of your ArkasTV source project (same folder as pubspec.yaml).
2. Push/commit the changes to a GitLab repository you own or have write access to, with GitLab CI runners enabled.
3. Open the project in GitLab -> Build -> Pipelines, run the manual build_android_apk job.
4. When the job finishes, open the job -> download its artifacts. The APK is:
   build/app/outputs/flutter-apk/app-release.apk

Note: this pipeline uses server_config.example.dart so server-backed account/update
features may be disabled in this build unless you supply the real server config.
