test_that("a cap of exactly equal weighting is not an empty domain", {
  for (n in c(49, 98, 103, 107, 161, 187)) {
    M <- matrix(as.numeric(seq_len(n) <= n %/% 2), 1)
    f <- check_feasibility(M, (n %/% 2) / n, upper = 1 / n)
    expect_identical(f$status, "attainable_to_tolerance")
    expect_equal(f$min_max_weight, 1 / n, tolerance = 1e-9)
    expect_identical(check_feasibility(M, .5, upper = .99 / n)$status, "empty_weight_domain")
  }
})
test_that("reordered target names are refused rather than matched by position", {
  M <- rbind(a = c(1, 0, 0), b = c(0, 1, 1))
  expect_error(check_feasibility(M, c(b = .8, a = .2)), "different order")
  expect_error(audit_calibration(M, c(b = .8, a = .2)), "different order")
  expect_identical(check_feasibility(M, c(a = .2, b = .8))$status, "attainable_to_tolerance")
  expect_identical(check_feasibility(M, c(x = .2, y = .8))$status, "attainable_to_tolerance")
})
test_that("heterogeneous concentration matches a hand-solved case", {
  # Three identical columns must carry 0.9; one is capped at 0.1, so 0.4 each.
  M <- matrix(c(1, 1, 1, 0), 1)
  f <- check_feasibility(M, .9, upper = c(.1, 1, 1, 1))
  expect_equal(f$min_max_weight, .4, tolerance = 1e-9)
  f <- check_feasibility(M, .9, lower = c(0, .6, 0, 0))
  expect_equal(f$min_max_weight, .6, tolerance = 1e-9)
})

test_that("large boxes distinguish rounding from insufficient or excess mass", {
  n <- 10000L
  M <- matrix(rep(c(0, 1), n / 2), 1)
  below <- (1 - 1.5e-12) / n
  above <- (1 + 1.5e-12) / n
  status <- function(...) check_feasibility(M, .5, ..., concentration = FALSE)$status
  expect_identical(status(upper = below), "empty_weight_domain")
  expect_identical(status(lower = above), "empty_weight_domain")
  expect_identical(status(upper = rep(c(.5, 1.5), n / 2) * below), "empty_weight_domain")
  expect_identical(status(lower = rep(c(.5, 1.5), n / 2) * above), "empty_weight_domain")
  expect_identical(status(lower = below, upper = above), "attainable_to_tolerance")
  f <- check_feasibility(M, .5, lower = 1/n, upper = 1/n)
  expect_identical(f$status, "attainable_to_tolerance")
  expect_equal(f$weight_witness, c(.5, .5), tolerance = 1e-15)
  expect_equal(f$min_max_weight, 1/n, tolerance = 1e-9)
})

test_that("normalized limits are never rejected solely for summation error", {
  # Reduce() adds in double precision, as sum() does on ARM Macs, so every
  # platform tests the larger error.
  sums <- list(platform = sum, double = function(x) Reduce(`+`, x))
  check <- function(d, label) {
    n <- length(d)
    M <- matrix(as.numeric(seq_len(n) <= n %/% 2), 1)
    for (s in names(sums)) {
      p <- d / sums[[s]](d)
      target <- min(1, sum(p[M == 1]))
      status <- function(...) check_feasibility(M, target, ..., concentration = FALSE)$status
      results <- c(status(upper = p), status(lower = p), status(lower = p, upper = p))
      allowed <- "attainable_to_tolerance"
      if (s == "double" || .Machine$sizeof.longdouble <= 8)
        allowed <- c(allowed, "numerically_ambiguous")
      if (!all(results %in% allowed)) fail(paste(label, "n =", n, s, results))
      if (any(results == "numerically_ambiguous"))
        expect_identical(status(lower = p * (1 - 1e-9), upper = p * (1 + 1e-9)),
                         "attainable_to_tolerance")
    }
  }
  for (d in c(757 / 15, 33.847, .1, 1.1))
    for (n in c(seq(2, 200, by = 3), 1000, 10000)) check(rep(d, n), paste("d =", d))
  for (n in c(50, 500, 5000)) check(1 + (seq_len(n) * 7919) %% 101 / 37, "unequal")
  succeed()
})

test_that("uncertain normalization explains both directions before solving", {
  for (n in c(20000L, 100000L)) {
    M <- matrix(rep(c(0, 1), n / 2), 1)
    short <- check_feasibility(M, .5, upper = (1 - 1.5e-12) / n)
    over <- check_feasibility(M, .5, lower = (1 + 1.5e-12) / n)
    expect_identical(short$status, "numerically_ambiguous")
    expect_identical(over$status, "numerically_ambiguous")
    expect_match(short$reason, "Upper limits.*less than one.*rounding")
    expect_match(over$reason, "Lower limits.*more than one.*rounding")
    expect_null(short$weight_witness)
    expect_null(over$weight_witness)
  }
})

test_that("both normalization thresholds are inclusive", {
  n <- 64L
  M <- matrix(0, 1, n)
  status <- function(e) check_feasibility(M, 0, upper = (1 - e * .Machine$double.eps) / n)$status
  expect_identical(status(16), "attainable_to_tolerance")
  expect_identical(status(17), "numerically_ambiguous")
  expect_identical(status(48), "numerically_ambiguous")
  expect_identical(status(49), "empty_weight_domain")
})
