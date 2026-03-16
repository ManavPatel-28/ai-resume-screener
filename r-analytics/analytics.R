# Resume Screener - R Analytics
# Run: Rscript analytics.R
# Install packages: install.packages(c("RPostgres","ggplot2","dplyr","tidyr","jsonlite","scales"))

library(RPostgres)
library(ggplot2)
library(dplyr)
library(tidyr)
library(jsonlite)
library(scales)

# ── Database connection ────────────────────────────────────────────────────────
con <- dbConnect(
  RPostgres::Postgres(),
  dbname   = "resume_screener",
  host     = "localhost",
  port     = 5432,
  user     = "postgres",
  password = Sys.getenv("DB_PASSWORD", "yourpassword")
)

# ── Load data ──────────────────────────────────────────────────────────────────
df <- dbGetQuery(con, "SELECT * FROM screening_analytics ORDER BY created_at DESC")
dbDisconnect(con)

cat("✅ Loaded", nrow(df), "screening records\n")

# ── 1. Score Distribution ──────────────────────────────────────────────────────
p1 <- ggplot(df, aes(x = score)) +
  geom_histogram(bins = 20, fill = "#4F46E5", color = "white", alpha = 0.85) +
  geom_vline(aes(xintercept = mean(score)), color = "#EF4444", linetype = "dashed", linewidth = 1) +
  labs(
    title    = "Resume Match Score Distribution",
    subtitle = paste0("Mean score: ", round(mean(df$score), 1), "%"),
    x        = "Match Score (%)",
    y        = "Count"
  ) +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"))

ggsave("score_distribution.png", p1, width = 8, height = 5, dpi = 150)
cat("📊 Saved score_distribution.png\n")

# ── 2. Score by Job Title ──────────────────────────────────────────────────────
if (nrow(df) >= 5) {
  job_scores <- df %>%
    group_by(job_title) %>%
    summarise(
      avg_score = mean(score),
      count     = n(),
      .groups   = "drop"
    ) %>%
    arrange(desc(avg_score)) %>%
    head(10)

  p2 <- ggplot(job_scores, aes(x = reorder(job_title, avg_score), y = avg_score, fill = avg_score)) +
    geom_col(show.legend = FALSE) +
    coord_flip() +
    scale_fill_gradient(low = "#FCA5A5", high = "#16A34A") +
    labs(title = "Average Match Score by Job Title", x = NULL, y = "Avg Score (%)") +
    theme_minimal(base_size = 12)

  ggsave("score_by_job.png", p2, width = 9, height = 5, dpi = 150)
  cat("📊 Saved score_by_job.png\n")
}

# ── 3. Skills Gap Analysis ────────────────────────────────────────────────────
# Unnest the missing_skills arrays (stored as PostgreSQL text arrays)
if (!is.null(df$missing_skills)) {
  missing_flat <- df %>%
    rowwise() %>%
    mutate(skills_list = list(fromJSON(gsub("\\{", "[", gsub("\\}", "]", missing_skills))))) %>%
    unnest(skills_list) %>%
    rename(skill = skills_list)

  skill_counts <- missing_flat %>%
    count(skill, sort = TRUE) %>%
    head(15)

  p3 <- ggplot(skill_counts, aes(x = reorder(skill, n), y = n)) +
    geom_col(fill = "#F59E0B", color = "white", alpha = 0.9) +
    coord_flip() +
    labs(
      title    = "Top Missing Skills (Skill Gaps)",
      subtitle = "Most commonly absent skills across all screenings",
      x        = NULL,
      y        = "Frequency"
    ) +
    theme_minimal(base_size = 12)

  ggsave("skill_gaps.png", p3, width = 9, height = 6, dpi = 150)
  cat("📊 Saved skill_gaps.png\n")
}

# ── 4. Statistical Summary ────────────────────────────────────────────────────
summary_stats <- df %>%
  summarise(
    total_screenings = n(),
    avg_score        = round(mean(score), 2),
    median_score     = round(median(score), 2),
    sd_score         = round(sd(score), 2),
    top_25pct        = quantile(score, 0.75),
    pass_rate_60     = round(mean(score >= 60) * 100, 1),
    pass_rate_80     = round(mean(score >= 80) * 100, 1),
    avg_exp_years    = round(mean(experience_years, na.rm = TRUE), 1)
  )

cat("\n═══════════════════════════════════\n")
cat("   RESUME SCREENING ANALYTICS\n")
cat("═══════════════════════════════════\n")
cat("Total screenings :", summary_stats$total_screenings, "\n")
cat("Average score    :", summary_stats$avg_score, "%\n")
cat("Median score     :", summary_stats$median_score, "%\n")
cat("Std deviation    :", summary_stats$sd_score, "\n")
cat("Pass rate (≥60%) :", summary_stats$pass_rate_60, "%\n")
cat("Pass rate (≥80%) :", summary_stats$pass_rate_80, "%\n")
cat("Avg experience   :", summary_stats$avg_exp_years, "years\n")
cat("═══════════════════════════════════\n\n")

# Export summary JSON for Power BI
write_json(summary_stats, "analytics_summary.json", pretty = TRUE)
cat("✅ Exported analytics_summary.json\n")
