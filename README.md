# nvim

## Features
### Terminal
Use `Alt+n`, where `n` is a digit `0 <= n <= 9`, this command will toggle a terminal window and keep its buff while the terminal process running.

## Project Layout
```
.
├── README.md              # This file you are reading.
├── init.lua               # Main entry point (call function from modules in lua/ folder).
├── lazy-lock.json
└── lua                    # All custom modules are placed inside here.
    ├── auto
    │   └── cmd.lua        # Custom autocommand goes here.
    ├── custom
    │   └── terminals.lua  # Terminal feature.
    ├── keymap
    │   └── general.lua    # QoL and editor keymaps.
    ├── plugins            # Plugins files (...).
    └── start
        ├── lazy-pkgmg.lua # Pluging manager.
        └── settings.lua   # General nvim configuration.
```

