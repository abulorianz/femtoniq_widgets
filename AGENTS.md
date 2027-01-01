# femtoniq_widgets — Agent Entry Point

> Taken from the owner's start prompt and his seven decisions of 2027-01-01.
> A new permanent rule here needs the owner's explicit approval.

Read this file before any change.

## Boundary

- A general, public package. It holds no code, names, texts, colors, fonts or
  customers of any app that uses it. An app's needs become general options.
- It never holds a secret. Copying one to the clipboard and clearing it is the
  app's work.
- Inspiration from another package is shown to the owner first, with its
  license, and used only once he approves. No code is copied.

## What the package keeps

- Public classes start with `Fq`.
- Colors come from the `FqColors` theme extension, and the font from the app's
  theme.
- The runtime dependencies are Flutter and `material_ui`. A new one needs the
  owner's approval.
- A widget's own small state is a private `ValueNotifier`, disposed with the
  widget, in a file named in `tool/source_rules.dart`. No `setState`, and no
  state management package.
- Moving a widget here does not change its look. An improvement is a commit of
  its own.

## Work

- `main` takes changes only through a branch, a pull request and a passing CI.
  No force push. Give the full commit SHA after any change.
- No tool's name or signature in a commit, a branch, a pull request or a file.
  `tool/pr_text.py` checks it.
- The owner publishes.
- Every widget has tests, and every fixed bug has a test that fails without the
  fix.
- Before a pull request, all of these. A check that did not run is reported as
  `NOT VERIFIED`.

```sh
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test
python3 -I tool/pr_text_test.py
```
