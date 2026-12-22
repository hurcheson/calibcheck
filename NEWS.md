# calibcheck 0.1.1

* Expanded the package description with practical guidance and references. Added the CRAN DOI to the package citation.
* `check_feasibility()` now distinguishes small rounding errors in normalized limits from an empty weight domain. When rounding could explain a larger discrepancy, it returns `numerically_ambiguous` with a `reason` identifying the lower or upper limits. The help page explains how to widen limits when the analysis permits it.
* `check_feasibility()` and `audit_calibration()` now stop when `names(target)` and `rownames(M)` hold the same labels in a different order. These were previously matched by position without a message.
* The concentration diagnostic for bounded problems now works on support patterns instead of individual columns, which can speed up samples with repeated columns. It can still return `NA` if the solver times out or the result cannot be verified.

# calibcheck 0.1.0

Initial release.

* Added categorical data-frame conversion with explicit margin and level labels.
* Added numerical minimum maximum-weight diagnostics for heterogeneous box constraints, with an option to skip the extra LP.
* Accept logical binary matrices and warn before correcting tiny upper-end target roundoff.
* Expand exact certificate boundary and retry tests; an exactly zero residual certificate is decisive for every positive tolerance.
* Provide MIT licensing, persistent maintainer contact, documentation, and reproducible examples.
