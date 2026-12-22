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

# The survey manual flags the published scale of pw. Its corrected constant
# gives identical proportions because the audit normalizes all weights.
corrected <- audit_calibration(M, target, raw = rep(757 / 15, ncol(M)))
stopifnot(max(abs(corrected$raw$ledger$achieved - base$raw$ledger$achieved)) < 1e-12)

# For these mutually exclusive types, assigning equal shares within each
# type attains the target as soon as the largest required share is allowed.
multiples <- c(1, 1.25, 1.5, required * ncol(M), 1.6, 2)
minimum <- vapply(multiples, function(multiplier) {
  fit <- check_feasibility(M, target, upper = multiplier / ncol(M))
  stopifnot(abs(fit$upper - fit$lower) < 1e-8)
  fit$upper
}, numeric(1))
stopifnot(abs(minimum[1] - base$raw$gap) < 1e-8,
          all(minimum[4:6] < 1e-8))
print(data.frame(multiple = multiples, minimum_percentage_points = 100 * minimum))
