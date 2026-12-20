# unit — ported C unit tests

Rust ports of git's C unit tests (`git/t/unit-tests/u-*.c`, git v2.56.1) that
check behaviour of formats and algorithms ferabido implements. They run against
ferabido's library crates, which are pulled from
[ferabido `main`](https://github.com/ferabido/ferabido) as git dependencies. This
crate is GPL-2.0 like the tests it is derived from, is never published and is
never part of ferabido (ferabido issue #8, ADR 0001).

```sh
cd unit
cargo test                 # uses the ferabido main commit in the local Cargo.lock
cargo update && cargo test # pick up the latest ferabido main
```

`Cargo.lock` is not committed: the tests always follow ferabido `main`.

## Porting rules

- One file per upstream file: `t/unit-tests/u-foo-bar.c` becomes
  `tests/u_foo_bar.rs`, one `#[test]` per upstream `test_<suite>__<case>`
  function with the same case name.
- Each file starts with `SPDX-License-Identifier: GPL-2.0-only` and a header
  naming the upstream path and git version.
- Same cases and expected values as upstream. The clar harness and C helpers
  (strbuf, test-lib) are replaced by plain Rust; note other deviations in the
  file header.
- A file is ported when the ferabido type it tests is on ferabido `main`; until then it
  stays in the "pending" table with the ferabido issue that brings the type.
- Implementation work on ferabido may read these ports, but never git's C/Rust
  implementation (ferabido CLEANROOM.md).

## Status

### Ported

| Upstream file | Port | ferabido crate | Issue |
|---|---|---|---|
| `u-hash.c` | `tests/u_hash.rs` | `ferabido-hash` (`Hasher`, `HashKind`) | #11, #12 |
| `u-oid-array.c` | `tests/u_oid_array.rs` | `ferabido-odb` (`ObjectDatabase::all_objects` over several loose stores), `ferabido-hash` (`ObjectId` order, `Prefix::cmp_oid` search) | #8 |
| `u-oidmap.c` | `tests/u_oidmap.rs` | `ferabido-hash` (`ObjectId` as `HashMap` key) | #8 |
| `u-oidtree.c` | `tests/u_oidtree.rs` | `ferabido-odb` (`ObjectDatabase::contains`, `resolve_prefix`); `insert_overwrites_data` not ported: ferabido keeps no payload per id | #8, #32 |
| `u-urlmatch-normalization.c` | `tests/u_urlmatch_normalization.rs` | `ferabido-config` (`urlmatch::Url::parse`), `ferabido-remote` (`url::parse_connect_url`); `length` not ported (ferabido builds no normalized string); 45 checks ferabido does not pass yet are listed in `KNOWN_GAPS` and skipped | #8, #159 |
| `u-trailer.c` | `tests/u_trailer.rs` | `ferabido-trailer` (`parse` without divider); the raw text of trailer lines is not checked (ferabido keeps none) | #129, #407 |
| `u-prio-queue.c` | `tests/u_prio_queue.rs` | `ferabido-revwalk` (`PrioQueue`; LIFO mode from the start instead of clearing the compare function) | #266 |
| `u-utf8-width.c` | `tests/u_utf8_width.rs` | `ferabido-messages` (`width::display_width`, `display_width_raw`, `align`) | #266 |
| `u-dir.c` (part) | `tests/u_dir.rs` | `ferabido-pathspec` (`Pathspec::common_prefix`); `within_depth` pending, see below | #8, #106 |

### Pending: ported once the ferabido type exists

| Upstream file | What it tests | Needs | Issue |
|---|---|---|---|
| `u-list-objects-filter-options.c` | `--filter=` spec parsing | partial clone filters | #24 |
| `u-dir.c` (`within_depth`) | path depth limit of the directory walk | directory walk (`--max-depth`) | #37 |
| `u-reftable-basics.c` | reftable helpers (binary search, prefix compression, varints) | reftable | #31 |
| `u-reftable-block.c` | reftable blocks: write, read, seek | reftable | #31 |
| `u-reftable-merged.c` | merged tables | reftable | #31 |
| `u-reftable-pq.c` | merge priority queue | reftable | #31 |
| `u-reftable-readwrite.c` | table read/write round trips | reftable | #31 |
| `u-reftable-record.c` | record encoding (ref, log, obj, index) | reftable | #31 |
| `u-reftable-stack.c` | `tables.list` stack, auto-compaction | reftable | #31 |
| `u-reftable-table.c` | table reader, iterators | reftable | #31 |
| `u-reftable-tree.c` | reftable's binary tree | reftable | #31 |

### Not ported

C containers and helpers without a ferabido counterpart; Rust's standard library
covers them.

| Upstream file | Reason |
|---|---|
| `u-strbuf.c` | C string buffer (`String`/`Vec<u8>`) |
| `u-strvec.c` | C string vector (`Vec<String>`) |
| `u-string-list.c` | C string list |
| `u-mem-pool.c` | C memory pool allocator |
| `u-hashmap.c` | C hash map (`HashMap`) |
| `u-strcmp-offset.c` | C string compare helper |
| `u-ctype.c` | git's own `ctype` table (`u8::is_ascii_*`) |
| `u-example-decorate.c` | C object decoration example |
| `u-odb-inmemory.c` | git's in-memory object database internals |

Single cases not ported (the rest of the file is): `u-oidtree.c`
`insert_overwrites_data` (per-id payload of git's oidtree; ferabido's prefix lookup
stores ids only), `u-urlmatch-normalization.c` `length` (length of git's
normalized URL string; ferabido keeps the normalized URL as parts).

Ports run every case with SHA-1 and SHA-256; `GIT_TEST_DEFAULT_HASH` limits
them to one, as upstream. `tests/common/mod.rs` is the port of `lib-oid.c`.

Support files (`unit-test.[ch]`, `test-lib.[ch]`, `lib-oid.[ch]`,
`lib-reftable.[ch]`, `clar/`, `generate-clar-*.sh`) are the C harness and are
not ported; the helpers a port needs are rewritten in the port.
