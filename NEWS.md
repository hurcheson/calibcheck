# calibcheck 0.1.1

* Expanded the package description with practical guidance and references. Added the CRAN DOI to the package citation.
* `check_feasibility()` no longer reports `empty_weight_domain` when bounds such as `rep(1/n, n)` or `d/sum(d)` miss one by a rounding error. The allowance is limited to the error that summing `n` weights can produce, including on platforms without extended precision.
* `check_feasibility()` and `audit_calibration()` now stop when `names(target)` and `rownames(M)` hold the same labels in a different order. These were previously matched by position without a message.
* The concentration diagnostic for bounded problems now works on support patterns instead of individual columns, which can speed up samples with repeated columns. It can still return `NA` if the solver times out or the result cannot be verified.

# calibcheck 0.1.0

Initial release.

* Added categorical data-frame conversion with explicit margin and level labels.
* Added numerical minimum maximum-weight diagnostics for heterogeneous box constraints, with an option to skip the extra LP.
* Accept logical binary matrices and warn before correcting tiny upper-end target roundoff.
* Expand exact certificate boundary and retry tests; an exactly zero residual certificate is decisive for every positive tolerance.
* Provide MIT licensing, persistent maintainer contact, documentation, and reproducible examples.
