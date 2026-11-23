# =============================================================================
# Power / minimum detectable effect for a condition x insurance-type interaction
# Outcome: binary forgone care (year 2).  Model: logit(Y) ~ cond * ins
#   cond = chronic NCD (0/1);  ins = private (ref) / public / uninsured
# Effect size = ratio of odds ratios (ROR), i.e. the interaction on the
# multiplicative (odds) scale. ROR = 1 means no interaction.
#
# Two tools:
#   A. Analytic Wald power (fast; gives the curves and the MDE)
#   B. Simulation (checks A and gives power for the global 2-df interaction test)
# Survey design is handled approximately: N_eff = N / deff.
# ALL VALUES IN SECTION 1 ARE PLACEHOLDERS - replace with your MEPS numbers.
# =============================================================================
library(ggplot2)

# ---- 1. Assumptions (edit these) --------------------------------------------
N_total <- 3000                 # analytic cohort size (children, panels 25-28)
deff    <- 1.5                  # design effect (see kish_deff() below)
alpha   <- 0.05
alpha_c <- alpha / 2            # Bonferroni for the two 1-df interaction contrasts
target  <- 0.80                 # desired power

p_cond  <- 0.20                                           # P(chronic NCD)
p_ins   <- c(private = 0.55, public = 0.38, uninsured = 0.07)  # must sum to 1
p0      <- 0.03                 # risk of forgone care: no condition, private
or_cond <- 1.5                  # main-effect OR for condition (private ref)
or_ins  <- c(private = 1, public = 1.3, uninsured = 3)    # main-effect ORs, no condition

# ---- 2. Helpers --------------------------------------------------------------
# Starting point for deff: Kish approximation from the weights alone.
# Clustering/stratification adds to this; refine with svydesign()/svyglm() on real data.
kish_deff <- function(w) 1 + mean((w - mean(w))^2) / mean(w)^2

# The 6 cells (cond x ins): expected n, true risk, expected events
cell_table <- function(n_eff, ror = c(public = 1, uninsured = 1)) {
  d <- expand.grid(cond = 0:1, ins = names(p_ins), stringsAsFactors = FALSE)
  d$prob_cell <- c(1 - p_cond, p_cond)[d$cond + 1] * unname(p_ins[d$ins])
  ror_full <- c(private = 1, ror)
  d$eta <- qlogis(p0) + log(or_cond) * d$cond + log(or_ins[d$ins]) +
    log(ror_full[d$ins]) * d$cond
  d$p      <- plogis(d$eta)
  d$n      <- n_eff * d$prob_cell
  d$events <- d$n * d$p
  d
}

# SE of the interaction coefficient for one contrast (level vs private).
# In a saturated model it depends only on the four cells involved.
se_interaction <- function(n_eff, level, beta) {
  ror <- c(public = 1, uninsured = 1)
  ror[level] <- exp(beta)
  d <- cell_table(n_eff, ror)
  k <- d[d$ins %in% c("private", level), ]
  sqrt(sum(1 / (k$n * k$p * (1 - k$p))))
}

power_wald <- function(n_eff, level, beta, alpha) {
  se <- se_interaction(n_eff, level, beta)
  z  <- qnorm(1 - alpha / 2)
  pnorm(abs(beta) / se - z) + pnorm(-abs(beta) / se - z)
}

# Smallest ROR (>1) detected with the target power
mde_ror <- function(n_eff, level, alpha, target) {
  f <- function(b) power_wald(n_eff, level, b, alpha) - target
  if (f(log(100)) < 0) return(NA_real_)
  exp(uniroot(f, c(1e-3, log(100)))$root)
}

# ---- 3. What the cells look like under the null (check event counts first) ---
cat("\nExpected cell counts under NO interaction (N =", N_total,
    ", N_eff =", round(N_total / deff), "):\n")
print(cell_table(N_total / deff), digits = 3)

# ---- 4. Power curves ---------------------------------------------------------
levels_c <- c("public", "uninsured")
n_grid   <- c(1000, 2000, 3000, 5000)
curves <- do.call(rbind, lapply(n_grid, function(n) {
  do.call(rbind, lapply(levels_c, function(lv) {
    ror <- seq(1, 8, length.out = 80)
    data.frame(
      N = paste0("N = ", n, " (N_eff = ", round(n / deff), ")"),
      contrast = paste0("condition x ", lv, " (vs private)"),
      ror = ror,
      power = vapply(ror, function(r) power_wald(n / deff, lv, log(r), alpha_c), numeric(1))
    )
  }))
}))

p1 <- ggplot(curves, aes(ror, power, colour = N)) +
  geom_line(linewidth = 1) +
  geom_hline(yintercept = target, linetype = "dashed") +
  facet_wrap(~contrast) +
  scale_y_continuous(limits = c(0, 1), labels = scales::percent) +
  labs(x = "Interaction effect (ratio of odds ratios)", y = "Power",
       colour = NULL,
       title = "Power to detect a condition x insurance interaction",
       subtitle = sprintf("Two-sided Wald, alpha = %.3f per contrast, deff = %.1f", alpha_c, deff)) +
  theme_minimal(base_size = 12) + theme(legend.position = "bottom")
ggsave("power_curves.png", p1, width = 9, height = 4.5, dpi = 200)

# ---- 5. Minimum detectable effect vs sample size ----------------------------
deff_grid <- c(1, 1.5, 2)
n_seq     <- seq(500, 8000, by = 250)
mde <- do.call(rbind, lapply(deff_grid, function(dd) {
  do.call(rbind, lapply(levels_c, function(lv) {
    data.frame(deff = factor(dd), contrast = paste0("condition x ", lv, " (vs private)"),
               N = n_seq,
               MDE = vapply(n_seq, function(n) mde_ror(n / dd, lv, alpha_c, target), numeric(1)))
  }))
}))

p2 <- ggplot(mde, aes(N, MDE, colour = deff)) +
  geom_line(linewidth = 1) +
  geom_vline(xintercept = N_total, linetype = "dotted") +
  facet_wrap(~contrast) +
  coord_cartesian(ylim = c(1, 10)) +
  labs(x = "Total analytic N", y = "Minimum detectable ROR",
       colour = "Design effect",
       title = sprintf("Smallest interaction detectable with %d%% power", target * 100),
       subtitle = "Dotted line = current N_total") +
  theme_minimal(base_size = 12) + theme(legend.position = "bottom")
ggsave("mde_curves.png", p2, width = 9, height = 4.5, dpi = 200)

write.csv(mde, "mde_table.csv", row.names = FALSE)
cat("\nMDE at N_total =", N_total, "and deff =", deff, ":\n")
for (lv in levels_c)
  cat(sprintf("  condition x %-9s ROR >= %.2f\n", lv, mde_ror(N_total / deff, lv, alpha_c, target)))

# ---- 6. Simulation check (also gives the global 2-df test) ------------------
sim_power <- function(n_eff, ror, nsim = 1000, alpha = 0.05, seed = 1) {
  set.seed(seed)
  tab <- cell_table(n_eff, ror)
  n   <- round(n_eff)
  hits <- replicate(nsim, {
    idx <- sample.int(nrow(tab), n, replace = TRUE, prob = tab$prob_cell)
    dat <- data.frame(y = rbinom(n, 1, tab$p[idx]), cond = tab$cond[idx],
                      ins = factor(tab$ins[idx], levels = names(p_ins)))
    full <- suppressWarnings(glm(y ~ cond * ins, binomial, dat))
    main <- suppressWarnings(glm(y ~ cond + ins, binomial, dat))
    cf   <- summary(full)$coefficients
    pv   <- function(nm) if (nm %in% rownames(cf)) cf[nm, 4] else NA_real_
    c(global    = isTRUE(anova(main, full, test = "LRT")[2, "Pr(>Chi)"] < alpha),
      public    = isTRUE(pv("cond:inspublic")    < alpha_c),
      uninsured = isTRUE(pv("cond:insuninsured") < alpha_c))
  })
  rowMeans(hits)
}

# Example: simulate at the analytic MDE for the uninsured contrast -> should be ~0.80
r_star <- mde_ror(N_total / deff, "uninsured", alpha_c, target)
cat("\nSimulated power with ROR(uninsured) =", round(r_star, 2), ", ROR(public) = 1:\n")
print(sim_power(N_total / deff, c(public = 1, uninsured = r_star), nsim = 1000))

# Global 2-df test with both interactions present:
cat("\nSimulated power, both interactions = 2:\n")
print(sim_power(N_total / deff, c(public = 2, uninsured = 2), nsim = 1000))