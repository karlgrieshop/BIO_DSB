# Optional simulated example: each row is one independent biological replicate.
# These values are invented, not measurements from a real experiment.

set.seed(7051)
samples <- data.frame(
  sample_id = paste0("sample_", 1:12),
  condition = rep(c("control", "treatment"), each = 6),
  measurement = c(rnorm(6, mean = 10, sd = 2),
                  rnorm(6, mean = 12, sd = 2))
)

print(samples)
str(samples)
print(table(samples$condition))
print(aggregate(measurement ~ condition, data = samples, FUN = mean))

stripchart(measurement ~ condition, data = samples, vertical = TRUE,
           method = "jitter", pch = 19, ylab = "Simulated measurement")

control <- samples$measurement[samples$condition == "control"]
treatment <- samples$measurement[samples$condition == "treatment"]
cat("Treatment minus control mean:", mean(treatment) - mean(control), "\n")

# Welch's two-sample t-test assumes independent observations; it does not
# account for pairing or confounding. Here the contrast is treatment - control.
test <- t.test(treatment, control)
print(test)
cat("R version:", R.version.string, "\n")
