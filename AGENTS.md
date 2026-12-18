# analytics-flutter

Flutter monorepo for Segment analytics. The core package `segment_analytics` is in `packages/core`;
the destination plugins are in `packages/plugins/plugin_*`; `example/` is a sample app.

## Commands

Run from `packages/core` (see `devbox.json` and `.github/workflows/ci.yml`):

- Install: `flutter pub get`
- Analyze: `flutter analyze`
- Test: `flutter test --coverage`
- Regenerate JSON models: `bash build_json_models.sh`
- Regenerate Pigeon bindings: `bash build_pigeon_plugins.sh`

CI runs get, analyze and test for core and each plugin; plugins have no `test/` directory, so tests
run for core only. `devbox run check` runs the core sequence.

## Releasing

See `RELEASING.md`. Packages are versioned independently; release core before plugins.
