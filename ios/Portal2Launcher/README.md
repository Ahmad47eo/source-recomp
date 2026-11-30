# Portal 2 Natif Launcher

A SwiftUI launcher shell for the native Portal 2 recompilation project.

## What it does
- Lets the user select a Portal 2 game-data folder.
- Validates the expected `portal2/`, `platform/`, and `bin/` directories.
- Shows an advanced diagnostic log.
- Provides a Play button that is intentionally disabled from actually launching until the native engine is linked.

## Important
This project does not contain Portal 2 game data or Valve code. Use your own legally obtained copy.

## Next integration step
Link the existing source-recomp iOS runtime/executable into this SwiftUI target and replace `GameModel.launch()` with the engine entry point. Keep the game data outside the repository.
