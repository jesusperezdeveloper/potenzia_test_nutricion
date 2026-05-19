# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

**Nutrición MVP (`nutricion_mvp`)** — Flutter app (Android + iOS) that generates a weekly Mediterranean menu adjusted to the user's TDEE and macro split. The app is 100 % offline: catalog of recipes and CIQUAL nutritional data are bundled as JSON assets; profile + plan are persisted in `shared_preferences`. No backend, no analytics, no network.

The product is fully specified in two source-of-truth documents — **read these before changing functionality**:

- [doc/planning/app_prd.md](doc/planning/app_prd.md) — PRD (scope, US/UC/AC, NFRs, risks, data model, motor rules).
- [doc/planning/app_spec.md](doc/planning/app_spec.md) — technical spec. Note: the spec recommends `drift`, but the MVP intentionally uses `shared_preferences` + serialized JSON to avoid `build_runner`/codegen. Migration to drift, if ever needed, is localized to `lib/data/repositories/`.

Spec-driven tracking (US/UC/AC) lives under [doc/tracking/](doc/tracking/) — see its [README](doc/tracking/README.md) for the ID conventions (US-NN, UC-NNN, AC-NNN) and the PRD↔tracking mapping.

## Commands

Flutter version is pinned to **3.41.5** via FVM (`.fvmrc`). Use `fvm flutter …` if FVM is installed, otherwise plain `flutter …` works as long as the toolchain matches. All commands run from the repo root.

```bash
# Setup
flutter pub get
cd ios && pod install && cd ..       # iOS only, after pub get

# Run
flutter devices                       # list simulators / devices
flutter run                           # run on the active device

# Tests
flutter test                          # full suite
flutter test test/plan_generator_test.dart            # single file
flutter test --plain-name "AC-27"     # filter by test name substring

# Static analysis (must be 0 errors)
flutter analyze

# Regenerate the recipe catalog (recomputes macros from CIQUAL subset)
python3 scripts/build_recipes.py      # writes assets/recipes.json
```

## Architecture

Layered Riverpod + go_router app. The flow is **Splash → Disclaimer → Onboarding (6 steps) → Menú semanal → Detalle receta**, gated by what's persisted locally:

- `routing/router.dart`'s `_SplashPage` is the **decisor**: it reads the disclaimer flag and the persisted profile, then redirects to the right screen on first frame. Any change to the boot flow must go through here.
- All Riverpod providers (repositories + futures over them) are centralized in [lib/core/providers.dart](lib/core/providers.dart). Prefer adding new providers here rather than scattering them.

### Layers

- **`lib/domain/`** — pure Dart, no Flutter imports.
  - `enums.dart`: `Sexo`, `Actividad`, `Objetivo`, `Hueco`, `DiaSemana` (extensions live here too).
  - `models/`: `UserProfile`, `Recipe`, `WeeklyPlan` — plain data, JSON-serializable.
  - `services/tdee_calculator.dart`: Harris-Benedict revisada (Roza-Shizgal 1984) → TDEE → targets per objetivo.
  - `services/plan_generator.dart`: backtracking motor that fills 35 slots (7 days × 5 ingestas), applies frequency rules, runs a swap pass for weekly minima (`pescado ≥ 3`, `legumbre ≥ 2`), and retries up to 25 times before returning `ErrorMotor.sinSolucion`. Returns `Result<T, E>` from [core/result.dart](lib/core/result.dart) — do not throw from the motor.
- **`lib/data/repositories/`** — IO boundary. Profile, plan, and disclaimer flag hit `shared_preferences`. `recipe_repository.dart` loads the bundled `assets/recipes.json` + `assets/ciqual.json`. If persistence needs ever outgrow shared_preferences, this is the only layer that should change.
- **`lib/core/constants.dart`** — single source of truth for tunables: HB formulas, activity factors, kcal adjustments per objetivo, macro splits, frequency rules (`reglasFrecuencia`), validation bounds, and the prefs keys + `currentSchemaVersion`. Touch these here, not inline.
- **`lib/ui/`** — Flutter widgets organized by screen. Onboarding has its own `StateNotifier` controller in `onboarding/onboarding_controller.dart`.

### Critical invariants

- **"NO TE INVENTES NADA"** (PRD §16, hard rule from the Product Owner). The app must not fabricate recipes, ingredients, macros, or sources. Every macro is computed as `Σ (cantidad_g × value_per_100g / 100)` over CIQUAL entries — see `scripts/build_recipes.py`. If you add/edit recipes, **always** regenerate `assets/recipes.json` via that script; do not hand-edit macro values.
- TDEE and macros are calculated **once** at the end of onboarding and frozen on the profile. No edit-profile / recompute flow exists in MVP.
- The current `assets/recipes.json` is a **placeholder** (54 recipes labeled `"CIQUAL 2025 (subset placeholder)"`) — not editorially reviewed. Real catalog is a separate, blocking workstream (PRD §13).
- Tests cover the two pieces of business logic that matter: TDEE calculations and the plan generator's rule enforcement (AC-17, AC-26, AC-27..30). Keep them green; add new AC tests under the same naming convention.

## Stitch (UI design) integration

`.claude/settings.local.json` is wired to Stitch project `2295502963583355147` with `MOBILE` / `GEMINI_3_1_PRO`. Generated HTML mockups live in [doc/design/mvp/](doc/design/mvp/) alongside `potenzia_stitch_prompts.md` (the prompt log). When generating new screens via the Stitch MCP, save HTML there and append the prompt to that log. Follow the global Stitch protocol from `~/.claude/CLAUDE.md` (light mode only, one screen at a time, ask before each additional screen).

## Language

Respond in Spanish unless the user writes in another language. Code identifiers and the domain vocabulary (`hueco`, `ingesta`, `objetivo`, `actividad`, etc.) are in Spanish on purpose — keep that consistency when adding new code.
