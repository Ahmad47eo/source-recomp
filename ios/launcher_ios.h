#pragma once
#ifdef __cplusplus
extern "C" {
#endif

typedef int (*rt_ios_game_entry)(int argc, char **argv);

/* Shows the native game setup screen. Selecting a folder copies the user's
   Portal 2 data into Documents/game/portal2. Play then calls game_entry. */
int rt_ios_launcher_start(int argc, char **argv, rt_ios_game_entry game_entry);

#ifdef __cplusplus
}
#endif
