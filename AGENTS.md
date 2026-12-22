# EasySplit: guide for contributors and coding agents

EasySplit splits restaurant bills. The app scans a receipt, the server turns the
photo into items, charges and discounts, and the user drags friends onto items
to see who owes what.

This file is the guide for people and coding agents working in this repository.
`CLAUDE.md` only points here. Add conventions here, in the same change as the
code they describe.

| Folder | What it is |
|---|---|
| `easysplit_client/` | Flutter app (iOS). Package name `easysplit_flutter`. |
| `easysplit_server/` | Go/Gin API with one real endpoint, `POST /api/v1/receipts/process`. |
| `images/` | Pictures used by `README.md`. |

Setup steps are in [README.md](README.md).

## Never commit

This repository is public. Keep these out of every commit, including in tests,
docs and editor settings:

- `.env` files and any API key, AWS key or Google service-account JSON.
- Signing material: `*.jks`, `*.keystore`, `*.p8`, `*.p12`, `*.pem`, provisioning profiles.
- Server `logs/`: they can hold real receipts.
- Local agent and editor files: `.claude/`, `*.local.md`, `*.local.json`.

`.gitignore` covers most of these. Still check `git status` and the staged diff
before you commit.

## Server (`easysplit_server/`)

```
cp .env.example .env            # then fill in the values
go run main.go                  # needs all credentials, or it stops at startup
curl localhost:8080/health      # use your PORT; 8080 when it is unset

go test ./...                   # needs no credentials and no internet
go test -race ./...
go vet ./... && gofmt -l .      # gofmt must print nothing
```

- `go.mod` sets the Go version (1.26). Go downloads it when needed.
- **A local scan is not free or private.** It calls the real Google Vision and
  OpenAI APIs and stores the photo in the S3 bucket from your `.env`.

### Code map

| Path | Role |
|---|---|
| `main.go` | Startup order, HTTP server, graceful shutdown |
| `api/routes.go` | `SetupRouter` creates the services; `newRouter` sets middleware and routes |
| `api/controllers/upload_controller.go` | The scan: size thresholds, parallel Vision and S3, errors |
| `api/controllers/health_controller.go` | `GET /` and `GET /health` |
| `api/services/openai_service.go` | Request, retry, parsing, and `correctResponse` |
| `api/services/vision_service.go` | Text detection with Google Cloud Vision |
| `api/services/s3_service.go` | Photo upload |
| `api/services/image_resizer.go` | Resizing and the pixel limit; JPEG and PNG only |
| `api/middlewares/` | Recovery, request ID, request log, upload limit |
| `api/utils/constants.go` | Prompt, JSON schema, token limits, temperature |
| `config/config.go` | Settings and their defaults |
| `logger/logger.go` | JSON logs, level, optional file |

**Startup order matters:** logger, then config (which loads `.env`), then
`logger.Configure()`, then the router. Log settings in `.env` only apply after
the third step.

**Middleware order matters:** recovery, health routes, request ID, request log,
CORS, then the API routes.

### Server rules

**Do not break released apps.** Old app versions stay installed.

- Only add response fields. Never rename, remove or retype one.
- `TestResponseContract` holds the exact response bodies. If it fails, fix the
  code; edit its expected bodies only when adding a field on purpose.
- Every error must be JSON: the app decodes the body before it checks the status.
  Use `handleError`, or the same `error`, `error_code`, `error_detail` fields.

**Amounts are the product.**

- The app ignores `total` and adds up items, charges and discounts itself, so one
  wrong amount is a wrong bill.
- Discounts are zero or negative, and never `-0`.
- Compare amounts with `sameAmount`, never `==`.
- Add a case to `TestParseOpenAIResponse` for any change to `correctResponse`.

**Receipts are private.**

- Never log OCR text, item names, amounts, or the model's reply. Log counts,
  lengths and yes/no results. Tests check this.

**Prompt, schema and model.**

- Changing any of these needs a comparison on real receipts. Unit tests cannot
  show that extraction got worse.
- `buildReceiptRequest` picks parameters by model name. Check that a new model
  lands in the right group.
- The schema is strict: every property must also be in `Required`.

**Adding things.**

- A setting goes in `config/config.go` with a default that keeps today's
  behaviour (use `getNonEmptyEnv`), and in `.env.example`.
- An endpoint: handler in `api/controllers/`, logic in `api/services/`, register
  it in `newRouter` (uploads need `RequestBodyLimit`), test it in `api/routes_test.go`.
- Calls to outside services take the request's `ctx` and a timeout, sit behind an
  interface so tests can fake them, and recover from panics in goroutines.
- Tests must not need credentials or the internet. Use made-up receipts.

## Client (`easysplit_client/`)

```
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # after MobX / injectable / json changes
flutter analyze                                           # must stay at 0 issues
cd ios && pod install && cd ..
flutter run
```

- Flutter **3.47.0**; `pubspec.lock` is committed so every clone resolves the
  same packages. iOS plugins use CocoaPods, not Swift Package Manager.
- Set your server URL in `lib/common/utils/env/env.dart` (`localBaseUrl`).
- Generated files (`*.g.dart`, `lib/di/locator.config.dart`) are committed and
  never hand-edited: change the annotation and rerun `build_runner`.

### App flow and layout

Main flow: `home → camera | gallery | sample → transition (upload/OCR) → bill ⇄
(createItem | editItem | editCharge | friends) → shareBill`. Error branches:
`network-error`, `no-text-error`. Side pages: `settings → webview | sample`,
`fullSizeImage`.

- `lib/common/`: shared models, repositories and services (`interfaces/` +
  `implementations/`), app-wide stores, theme, widgets, utils (constants, env,
  logs, route, sessions).
- `lib/modules/<feature>/`: `bills`, `friends`, `home`, `images`, `sample`,
  `settings`, each with `pages/`, `stores/`, `widgets/`.
- `lib/di/`: DI bootstrap and the SQLite client and tables.

### Client conventions

**Dependency injection** (`injectable` + `get_it`, global `locator`):

- Interfaces in `.../interfaces/`, implementations in `.../implementations/`,
  registered with `@Singleton(as: Interface)` / `@LazySingleton(as: Interface)`.
- Inject collaborators through the constructor; don't call `locator<T>()` inside
  a store or service. The one exception is `ReceiptStore._friendStore`, looked
  up lazily because `FriendStore` reads the database when created.

**MobX stores:**

- `class FooStore = FooStoreBase with _$FooStore;` with a public
  `abstract class FooStoreBase with Store` and `part 'foo_store.g.dart';`.
- State is `@readonly` and changes only in the store's `@action`s. Don't mark
  read-only methods `@action`: an `Observer` calling them would never update.
- Widgets read store state inside an `Observer`. Never write to a store from `build()`.
- State changed after an `await` goes through an action (`runInAction` or an `@action`).
- Observable collections hold immutable values; replace an element with `copyWith`.

**Models and data:**

- `Friend` and `History` use `@JsonSerializable(fieldRename: FieldRename.snake)`;
  the SQLite row shape is the JSON shape.
- Receipt lines are `ReceiptItem {key, name, price}` and
  `ReceiptCharge {key, name, amount}` in `lib/common/models/receipt/`; discounts
  are stored negative.
- The JSON stored in history is user data: keep its shape so old rows still load.
- Item assignments are keyed by list index, and a deleted item stays with price 0.
  Don't reorder or remove from `items` without remapping assignments.
- Changing a table: bump `databaseVersion`, update the table DDL, and add an
  `_onUpgrade` step that works from every older version.

**Routing** (`lib/common/utils/route/`):

- Every path and name lives in `enum RoutePage` (`route_pages.dart`).
- Arguments travel in one immutable `*RouteExtra` class per route (`route_extras.dart`).
- `RouteUtils` (`route_utils.dart`) is the only place that navigates; pages never
  call `context.go/push/pop` or `Navigator.push` themselves.
- `push` to drill into a sub-page and `pop` back; `go` only to reset to a root.
  Bill sub-pages are pushed over the bill.
- System back does what the page's back button does (`handlesSystemBack: true`).
- Keep each route's transition unchanged unless the task is a UX change.

**UI, theme and strings:**

- Colors come from `AppColors` (`lib/common/theme/app_colors.dart`), never new
  `Color(...)` literals. Theme is `AppTheme.light` (Poppins everywhere).
- UI text goes in `strings.dart`, asset paths in `Assets` (`assets.dart`), both
  re-exported by `constants.dart`. English only.
- Reuse the widgets in `lib/common/widgets/` before writing new ones.
- Text scale is locked to 1.0 and orientation to portrait; layouts depend on it.

**Analyzer and style:**

- Guard `context` after an `await` with `mounted` / `context.mounted`.
- Never use `forEach` with an `async` callback.
- Prefer `const`; use `{super.key}` on public widgets.

## Working style

- Keep changes focused on the task; avoid drive-by refactors and formatting churn.
- No user-visible change unless the task asks for one.
- Changes to the bill math (`ReceiptStore.calculateTotal`, `calculatePersonBill`,
  charge pro-rating) or to the stored history format need unit tests.
- Match the naming, imports and patterns of the files you edit.
