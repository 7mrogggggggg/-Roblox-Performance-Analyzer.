# Roblox Performance Analyzer

Find the busiest branches of Workspace before profiling a large Roblox place. This read-only Command Bar script runs locally, makes no network requests and changes no instances.

## Run in Studio

1. Open a place in Edit mode. Open the Command Bar and Output.
2. Review [Analyzer.luau](Analyzer.luau), copy its entire contents into the Command Bar and run once.
3. Leave the scene unchanged while the scan runs. It yields every 2,500 instances.
4. Start with the largest top-level group. Compare the same place before and after a change, then measure frame time on your target device.

## Reading the report

- Counts include every descendant of Workspace, including each top-level object itself. The ten largest branches show total instances and BaseParts separately.
- Class rankings show which instance types dominate. Unanchored parts may be welded to anchored assemblies. CastShadow counts reflect the property setting.
- Repeated MeshId strings indicate asset reuse. Sharing a mesh can save memory. Distinct URLs for the same asset are counted separately.
- Streaming settings describe configuration. Use a client playtest to measure loading spikes. Counts alone cannot establish FPS, memory usage or the cause of lag.

Output may include private object names and asset IDs. Redact those before sharing a report.

## Tests

Run `lua test.lua` from the repository root with Lua 5.3 or newer. The test substitutes simulated objects for Studio and covers empty and large scenes. For a Studio smoke test, add a model containing two parts to an empty place and check for a three-instance branch with two parts.

Contributions welcome. For bug reports, include a minimal reproduction with synthetic objects. Licensed under [MIT](LICENSE).
