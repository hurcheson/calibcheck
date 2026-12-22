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
