# Docs index

Where to read, depending on what you are doing.

| Document | Read it when |
|---|---|
| [INSTALL.md](INSTALL.md) | You are installing. Follow it in order; each stage has a log gate. |
| [ARCHITECTURE.md](ARCHITECTURE.md) | You want to know why each file must sit where it does, and why FusionFix cannot coexist. |
| [TROUBLESHOOTING.md](TROUBLESHOOTING.md) | It crashes, hangs or shows nothing. Start from the crash signature. |
| [VERIFY.md](VERIFY.md) | You want the exact numbers that separate "working" from "almost working". |
| [KNOWN-ISSUES.md](KNOWN-ISSUES.md) | You hit something that looks like a bug. It is probably documented, with the evidence. |
| [fixes/](fixes/) | A dated fix that changed a shipped setting. |

## Fixes

| Date | Fix | Setting |
|---|---|---|
| 2026-11-29 | [The feeder panel that eats Alt+F4](fixes/2026-11-29-host-window-cast-panel.md) | `host_window=2` — the host runs windowless, so nothing is cast into the frame and nothing swallows Alt+F4 |

Each note records the change, why it works, what it costs, how to roll back, and the log lines that
confirm the fix took effect. They are dated rather than numbered so they never need renumbering.
