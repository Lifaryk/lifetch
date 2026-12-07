# lifetch

Minimalist, fast system fetch utility written in pure Bash.

![](image.png)

## Features & Modules

- **System:** user@host, OS, Kernel
- **Hardware:** CPU, GPU, Memory
- **Environment:** WM / DE 
- **Themes:** Presets (`rose`, `blue`, `green`, `mauve`, `red`, `yellow`)
- **Minimal Mode:** Compact text-only output without ASCII logo


## Flags

| Flag | Description |
| :--- | :--- |
| `--help`, `-h` | Show help message |
| `--minimal`, `-m` | Hide logo and show compact output (`OS`, `Kernel`, `Memory`) |
| `--theme`, `-t NAME` | Set accent color (`rose`, `blue`, `green`, `mauve`, `red` and `yellow`) |

## Quick Install

```bash
git clone [https://github.com/Lifaryk/lifetch](https://github.com/Lifaryk/lifetch)
cd lifetch
chmod +x install.sh
./install.sh
