# CSS Swim Timer

Flutter application for timing swim trials and tracking Critical Swim Speed results.

## Build and install as a PWA

Build the web release from this directory:

```sh
flutter build web --release
```

Publish the contents of `build/web` to an HTTPS host. On iPhone or iPad, open the site in Safari, use **Share**, then **Add to Home Screen** to install it.

Session settings, swimmer results, and running timer state are saved locally on the device and restored when the PWA is reopened. The timer accounts for elapsed time since its most recent saved snapshot. Browser site-data clearing or device storage cleanup can remove locally saved sessions; this does not synchronize data between devices.

### GitHub Pages

The repository [workflow](../.github/workflows/deploy-pwa.yml) builds and deploys this app when changes are pushed to `Release`, after tests and analysis pass. It builds with the repository-name base path so the PWA works at `https://will-robards.github.io/CSS_timer/`.

Before the first deployment, set the repository's **Settings → Pages → Build and deployment → Source** to **GitHub Actions**. After that one-time setting, pushes to `Release` deploy automatically; the workflow can also be started manually from the Actions tab.

## Run tests before publishing

Run the unit, widget, session-persistence, and PWA metadata tests:

```sh
flutter test
```

Run the browser-storage and app-start integration test in Chrome. Start a matching ChromeDriver in one terminal:

```sh
chromedriver --port=4444
```

Then run the test in another terminal:

```sh
flutter drive --no-dds --driver=test_driver/integration_test.dart --target=integration_test/pwa_browser_smoke_test.dart -d chrome
```

Use a ChromeDriver version that matches the installed Chrome browser and leave it running on port `4444` while the test runs.

The browser smoke test uses that browser's real local storage. The metadata test checks the manifest, iOS tags, and referenced icon files.

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
