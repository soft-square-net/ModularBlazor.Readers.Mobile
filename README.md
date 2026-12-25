# ModularBlazor.Readers.Mobile

The Flutter app readers use to follow a ModularBlazor site's news, posts and articles on Android and iOS, in Arabic
(right to left, the default) and English. It reads the public **Readers** service
(`soft-square-net/ModularBlazor.Readers`) only, never the newsroom.

## Withdrawn pictures

When the newsroom takes a file down (MD3), the API names it with `withdrawn` and no address. The app removes the bytes
it cached for that media id (it remembers each address it was given), shows "Image withdrawn" / «صورة محجوبة» in a box
of the picture's shape (posts, lists, saved posts, blocks and galleries; video and audio blocks too) and updates saved
posts. A phone that is offline, or has fetched nothing naming the file since the withdrawal, still holds its copy.

### الصور المحجوبة

عندما تحجب غرفة الأخبار ملفًا (MD3)، تسمّيه الواجهة بـ`withdrawn` دون عنوان. يحذف التطبيق ما خزّنه لمعرّف الوسيط
(يتذكّر كل عنوان وصله)، ويعرض «صورة محجوبة» في مربع بشكل الصورة (المنشورات والقوائم والمحفوظات والكتل والمعارض،
وكذلك كتل الفيديو والصوت)، ويحدّث المنشورات المحفوظة. الهاتف غير المتصل، أو الذي لم يجلب منذ الحجب أي إجابة تذكر
الملف، يحتفظ بنسخته.

## What it does (M1)

- **Home** (newest posts, the site's navigation as chips), **Sections**, section/category/topic lists with paging
  and pull to refresh, **Saved** posts (kept on the phone), and a **Search** tab (M2).
- **Posts** are drawn natively from the body blocks (`/v1/posts/{id}/blocks`), with the rendered HTML as a fallback:
  headings, paragraphs with bold/italic/links, quotes, lists, images at the size the screen needs (Storage renditions),
  galleries, embeds and media links. Keywords open topic lists; related posts follow the body. Share sends the permalink.
- **Authors:** each name in a post's byline opens the author's page: photo, name, biography and links
  (`/v1/authors/{id}`), then their posts, newest first. With an older API the page has the name and the posts.
- **Links:** a site address (shared link, link inside a post) opens in the app: `/v1/resolve` says which post it is,
  following one earlier address. Android App Links (`autoVerify`) and iOS universal links (`applinks:` associated
  domain in `ios/Runner/Runner.entitlements`) name the tenant's `SITE_HOST`. The site answers the matching
  `/.well-known/assetlinks.json` and `apple-app-site-association` from Readers.Api's `Readers:Apps:{tenant}`, which needs
  the app's signing SHA-256 and the Apple team id (see the Readers README, "App links").
- **Offline:** every answer is kept in SQLite with its ETag; the app revalidates (`If-None-Match` → `304`) and shows the
  kept copy, with a banner, when the network fails.
- **Languages:** Arabic by default (right to left), English; the reader picks among the site's cultures. Every request
  names the culture and the site (`X-Readers-Site`), so one API host can serve many sites.

## Search (M2)

One box searches the site's posts and its archive (`POST /v1/search`). While typing, suggestions show topics first,
then titles; topics open their lists. Results mark the matched words. Filters come from the facets: scope with counts
(all, current, archive), sections and years. The topics the query names appear as chips. When few posts match exactly,
the app says it is showing similar words. Searches are never stored offline, and a `503` says search is unavailable.

## White-label builds

One codebase, one app per tenant. `tenants/<tenant>.json` holds `APP_NAME`, `APP_ID`, `API_BASE_URL`, `SITE_HOST`,
`DEFAULT_LOCALE`, `SEED_COLOR`, `SPLASH_COLOR` and `SPLASH_COLOR_DARK`; the site's branding from `/v1/site` (logo,
primary color) overrides the look at run time. `tenants/<tenant>/` holds its images:

| File | Use |
|---|---|
| `icon.png` | Launcher icon, 1024×1024, no transparency (required) |
| `icon_foreground.png` | Android adaptive icon foreground, 1024×1024 with transparency, on `SEED_COLOR`; the outer 16% is cropped |
| `splash.png` | Splash logo, 1152×1152 with transparency; Android 12+ shows only the middle 768 circle |

```powershell
flutter run --dart-define-from-file=tenants/demo.json
```

Before building a tenant, on any platform:

```powershell
dart run tool/apply_tenant.dart tenants/demo.json
```

It writes the iOS identity (`ios/Flutter/Tenant.xcconfig`: bundle id, name, site host) and makes the icons and splash
screens for Android and iOS (`flutter_launcher_icons`, `flutter_native_splash`). Android reads the app id, name and host
from the build's defines. The generated files in `android/` and `ios/` are committed for the demo tenant only: commit
nothing a build for another tenant changes. Keep secrets and Firebase files out of `tenants/` (`*.local.json`, `google-services.json` and
`GoogleService-Info.plist` are ignored).

## Develop

- Flutter **3.50.1** (pinned in `.fvmrc` and `pubspec.yaml`), Riverpod 2, go_router, dio, drift.
- After changing tables or strings: `dart run build_runner build` and `flutter gen-l10n`; the generated files are
  committed.
- `flutter analyze` and `flutter test` (unit tests for models, blocks and the API client; widget tests in Arabic and
  English against a fake Readers server).
- CI (`.github/workflows/ci.yml`): format, analyze, test; debug APK on Linux; iOS `--no-codesign` on macOS. No signing
  or store upload yet.

The demo tenant points at `http://10.0.2.2:5610`, the Readers playground as the Android emulator sees the host.
