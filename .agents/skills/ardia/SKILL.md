---
name: ardia
description: Control the Ardia browser.
---

# Ardia

Run `~/.local/bin/ardia --skill` for the manual. Beyond that:

- Attach to open tabs by URL. `attachTab` doesn't know the IDs from `ardia tabs`.
- Niklas may be using the same tab. Take a screenshot right before you click by coordinates or type a password.
- `p.mouse` takes CSS pixels, so divide screenshot coordinates by `devicePixelRatio`.
- Pass secrets to `ardia browse script` through stdin, not as arguments.

## KVM

- The screen is a video: work with screenshots and `p.mouse`.
- `p.keyboard.type` loses Shift. Hold it yourself: `keyboard.down('Shift')`, `press('a')`, `keyboard.up('Shift')`.
- Turn on SSH first and do the rest over it. What macOS forbids over SSH works with `open -a Terminal /tmp/x.command`.
