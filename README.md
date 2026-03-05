# Companion REPO (weird idea but whatever)
This one creates the cache, that's it.
The rest below is slop generation, but it's decent.

# Emoji Picker Cache Generator

This repository generates the emoji search cache used by  
**Emoji Picker (Qt / KDE Wayland)**.

The cache is a compact text file that allows the picker to load instantly and perform fast emoji searches without needing to parse large datasets at runtime.

---

# Purpose

The emoji picker reads a pre-generated cache file located at:

```
~/.cache/emoji-picker/emoji.list
```

This repository builds that file from the **GitHub emoji dataset (`gemoji`)**.

Separating cache generation from the picker itself keeps the picker lightweight and avoids network or parsing overhead at startup.

---

# Output Format

Each line in the cache file represents one emoji.

Example:

```
🤣 :rofl: rofl rolling_on_the_floor_laughing lol lmao
```

Structure:

```
<emoji> <shortcode> <search tokens...>
```

Example:

| Field | Meaning |
|------|------|
| `🤣` | Unicode emoji |
| `:rofl:` | GitHub-style shortcode |
| `rofl rolling_on_the_floor_laughing lol lmao` | Search tokens |

The picker uses these tokens to implement fast fuzzy search.

---

# Generated File

The cache file is written to:

```
~/.cache/emoji-picker/emoji.list
```

Example:

```
😀 :grinning: smile happy
😃 :smiley: happy joy haha
😄 :smile: happy joy laugh pleased
😁 :grin:
😆 :laughing: satisfied happy haha
```

---

# Requirements

- Node.js
- Internet connection (to fetch emoji dataset)

---

# Building the Cache

Run:

```bash
./build-cache.sh
```

This script will:

1. Download the emoji dataset (`gemoji`)
2. Extract emoji, shortcode, and tags
3. Generate the optimized cache file
4. Save it to `~/.cache/emoji-picker/emoji.list`

---

# How the Cache Is Used

The main application reads the cache file at startup.

Architecture:

```
emoji-picker-cache (this repo)
        │
        │ generates
        ▼
~/.cache/emoji-picker/emoji.list
        │
        │ read by
        ▼
emoji-picker (Qt application)
```

This design keeps the UI application extremely fast because it only loads a simple text file.

---

# Related Project

Emoji picker UI:

```
https://github.com/qtov/kde-plasma-emoji-picker
```

---

# Why a Separate Repository?

Separating the cache generator provides several advantages:

- Keeps the picker binary small
- Avoids runtime network calls
- Makes the picker deterministic
- Allows regenerating the dataset independently

---

# License

MIT
