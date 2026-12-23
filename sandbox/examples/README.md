# Sandbox examples

Edit the Luau files in each directory and run
`python3 sandbox/examples/embed.py` from the workspace root. Commit the
updated [browser catalog](../web/examples.mjs) with the source changes.

Each project starts at `main.luau`. The [modules example](modules)
also contains two sibling files loaded with `require`.
[The index](index.json) controls display order, grouping, the expected
result and any override of the default gas budget. The type errors,
runaway loop and memory limit examples intentionally report errors.

These 22 projects and their catalog are adapted from Aldo Cortesi's
[Ruau Sandbox programs](https://github.com/cortesi/ruau-sandbox/tree/97ecfb4/crates/ruau-sandbox/programs)
and [example metadata](https://github.com/cortesi/ruau-sandbox/blob/97ecfb4/crates/ruau-sandbox/src/examples.rs),
under the [MIT license](../../LICENSE).
