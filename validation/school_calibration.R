# Run with calibcheck 0.1.0 and the survey package installed.
library(calibcheck)
data("api", package = "survey")
types <- c("E", "H", "M")
counts <- as.numeric(table(factor(apipop$stype, levels = types)))
target <- counts / nrow(apipop)
M <- t(vapply(types, function(x) as.numeric(apiclus1$stype == x),
              numeric(nrow(apiclus1))))
cap <- 1.5 / ncol(M)
base <- audit_calibration(M, target, raw = apiclus1$pw,
                          target_num = counts, target_den = nrow(apipop))
bounded <- check_feasibility(M, target, upper = cap)
required <- max(target / rowSums(M))
gap <- max(target - cap * rowSums(M))
stopifnot(base$feasibility$upper < 1e-8,
          abs(bounded$lower - gap) < 1e-8, abs(bounded$upper - gap) < 1e-8)
print(data.frame(type = types, population = counts, sample = rowSums(M),
                 target = target, achieved = base$raw$ledger$achieved))
print(c(raw_gap = base$raw$gap, minimum = base$feasibility$upper,
        cap = cap, bounded_gap = gap, required_cap = required,
        multiple_of_equal_weight = required * ncol(M)))
