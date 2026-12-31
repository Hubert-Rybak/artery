# bdu scanner

These sources come from [anomalyco/blood v0.0.28](https://github.com/anomalyco/blood/tree/c3b7430d145ebedb7248e0b92a86780d14c8c211/apps/bdu) under the included [MIT license](LICENSE). Artery supplies this package manifest to use the scanner without the terminal executable or its host permissions. The shared directory walker still comes from the matching Blood toolchain.

The model and scan files are unchanged. The formatting and hard-link files contain selected upstream functions. `path.blood` contains two helpers from `report.blood`. The selection omits the CLI, terminal screens, report commands, multi-root merging and deletion routines.

To verify every imported source line, run the following from the Artery checkout with a local Blood clone containing the release commit.

```sh
./scripts/verify-bdu.sh /path/to/blood
```

When updating Blood, review the scanner changes and update the revision and extraction ranges in the [verification script](../../scripts/verify-bdu.sh). Re-run the hard-link, symlink, accounting and cancellation tests with the matching compiler.
