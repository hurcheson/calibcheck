# calibcheck (development version)

* `check_feasibility()` no longer reports `empty_weight_domain` when bounds such as `rep(1/n, n)` sum to one minus a rounding error.
* `check_feasibility()` and `audit_calibration()` now stop when `names(target)` and `rownames(M)` hold the same labels in a different order. These were previously matched by position without a message.
* The concentration diagnostic for bounded problems now works on support patterns instead of individual columns, so large samples no longer time out to `NA`.

# calibcheck 0.1.0

Initial release.

* Added categorical data-frame conversion with explicit margin and level labels.
* Added numerical minimum maximum-weight diagnostics for heterogeneous box constraints, with an option to skip the extra LP.
* Accept logical binary matrices and warn before correcting tiny upper-end target roundoff.
* Expand exact certificate boundary and retry tests; an exactly zero residual certificate is decisive for every positive tolerance.
* Provide MIT licensing, persistent maintainer contact, documentation, and reproducible examples.
