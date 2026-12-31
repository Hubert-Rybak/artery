# bdu scanner

These sources come from [anomalyco/blood v0.0.28](https://github.com/anomalyco/blood/tree/c3b7430d145ebedb7248e0b92a86780d14c8c211/apps/bdu) under the included [MIT license](LICENSE). Artery supplies this package manifest to use the scanner without the terminal executable or its host permissions. The shared directory walker still comes from the matching Blood toolchain.

The formatting and hard-link files contain selected upstream functions. `path.blood` contains two helpers from `report.blood`. The selection omits the CLI, terminal screens, report commands, multi-root merging and bdu’s deletion routines.

Artery adds [preview.blood](preview.blood) and a small set of changes to the model and scanner. The walker reports batches through its existing worker slots and checks for cancellation between chunks, including inside large flat folders. Each worker tracks at most 256 top-level directory names and the 64 largest direct files. The window merges these summaries without accessing the scan buffers. The preview includes all measured bytes, even when entries fall outside those limits. Hard-link accounting is provisional until the final rollup.

The tree also keeps a parallel array of file IDs for [deletion checks](../../src/delete.blood). This costs eight bytes per entry after scanning. It avoids keeping a full extra metadata record for every file.

Use a local Blood clone containing the release commit to verify the imported source and the expected scanner changes.

```sh
./scripts/verify-bdu.sh /path/to/blood
```

Add `--diff` after the checkout path to review the local patch. When updating Blood, review the scanner changes and update the revision, patch digest and extraction ranges in the [verification script](../../scripts/verify-bdu.sh). Re-run the hard-link, symlink, accounting and cancellation tests with the matching compiler.
