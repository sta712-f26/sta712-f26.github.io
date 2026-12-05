library(tidyverse)

qresid_zeroinfl <- function(zi_m){
  y <- zi_m$y
  pred_probs <- predict(zi_m, type="prob")
  resids <- rep(NA, length(y))
  for(i in seq_along(y)){
    cdf_b <- sum(pred_probs[i,1:(y[i]+1)])
    if(y[i] == 0){
      cdf_a <- 0
    } else {
      cdf_a <- sum(pred_probs[i,1:y[i]])
    }
    
    resids[i] <- qnorm(runif(1, cdf_a, cdf_b))
  }
  return(resids)
}



serengeti <- read.csv("https://sta214-s23.github.io/projects/serengeti.csv")


serengeti |>
  select(siteID, ndvi, zebra.count, fire, 
         amRivDist, LriskDry, T50) |>
  gtsummary::tbl_summary()


serengeti |>
  ggplot(aes(x = ndvi)) +
  geom_histogram() +
  theme_bw()

serengeti |>
  ggplot(aes(x = topi.count)) +
  geom_bar() +
  theme_bw()


serengeti |>
  ggplot(aes(x = ndvi, y = topi.count)) +
  geom_point() +
  theme_bw()

serengeti |>
  ggplot(aes(x = amRivDist, y = topi.count)) +
  geom_point() +
  theme_bw() +
  geom_jitter()

serengeti |>
  ggplot(aes(x = as.factor(amRivDist), y = topi.count)) +
  geom_point() +
  geom_jitter() +
  theme_bw()


m1 <- glm(topi.count ~ ndvi, family = poisson, data = serengeti)

summary(m1)

topmodels::rootogram(m1)

serengeti |>
  mutate(qres = statmod::qresid(m1)) |>
  ggplot(aes(x = ndvi, y = qres)) +
  geom_point() +
  theme_bw() +
  geom_smooth()

serengeti |>
  mutate(qres = statmod::qresid(m1)) |>
  ggplot(aes(sample = qres)) +
  geom_qq() +
  geom_qq_line() +
  geom_abline(slope = 1, intercept = 0, lty = 2, color = "orange") +
  theme_bw()


m2 <- MASS::glm.nb(topi.count ~ ndvi, data = serengeti)
summary(m2)

topmodels::rootogram(m2)

serengeti |>
  mutate(qres = statmod::qresid(m2)) |>
  ggplot(aes(x = ndvi, y = qres)) +
  geom_point() +
  theme_bw() +
  geom_smooth()

serengeti |>
  mutate(qres = statmod::qresid(m2)) |>
  ggplot(aes(sample = qres)) +
  geom_qq() +
  geom_qq_line() +
  geom_abline(slope = 1, intercept = 0, lty = 2, color = "orange") +
  theme_bw()


m3 <- pscl::zeroinfl(topi.count ~ ndvi, data = serengeti,
                     dist = "poisson")
summary(m3)

topmodels::rootogram(m3)

serengeti |>
  mutate(qres = qresid_zeroinfl(m3)) |>
  ggplot(aes(x = ndvi, y = qres)) +
  geom_point() +
  theme_bw() +
  geom_smooth()

serengeti |>
  mutate(qres = qresid_zeroinfl(m3)) |>
  ggplot(aes(sample = qres)) +
  geom_qq() +
  geom_qq_line() +
  geom_abline(slope = 1, intercept = 0, lty = 2, color = "orange") +
  theme_bw()


m4 <- pscl::zeroinfl(topi.count ~ ndvi, data = serengeti, 
                     dist = "negbin")
summary(m4)

topmodels::rootogram(m4)

serengeti |>
  mutate(qres = qresid_zeroinfl(m4)) |>
  ggplot(aes(x = ndvi, y = qres)) +
  geom_point() +
  theme_bw() +
  geom_smooth()

serengeti |>
  mutate(qres = qresid_zeroinfl(m4)) |>
  ggplot(aes(sample = qres)) +
  geom_qq() +
  geom_qq_line() +
  geom_abline(slope = 1, intercept = 0, lty = 2, color = "orange") +
  theme_bw()



m5 <- glm(topi.count ~ ndvi + fire + 
            amRivDist + LriskDry + T50, 
          family = poisson, data = serengeti)

summary(m5)

car::vif(m5)

# question: why is the standard error for fire so high?


m6 <- glm(topi.count ~ ndvi + amRivDist +  
            LriskDry + T50, 
          family = poisson, data = serengeti)

summary(m6)

topmodels::rootogram(m6)

serengeti |>
  mutate(qres = statmod::qresid(m6)) |>
  ggplot(aes(x = ndvi, y = qres)) +
  geom_point() +
  theme_bw() +
  geom_smooth()

serengeti |>
  mutate(qres = statmod::qresid(m6)) |>
  ggplot(aes(sample = qres)) +
  geom_qq() +
  geom_qq_line() +
  geom_abline(slope = 1, intercept = 0, lty = 2, color = "orange") +
  theme_bw()





m7 <- MASS::glm.nb(topi.count ~ ndvi + amRivDist +  
                     LriskDry + T50, 
            data = serengeti)

summary(m7)

topmodels::rootogram(m7)

serengeti |>
  mutate(qres = statmod::qresid(m7)) |>
  ggplot(aes(x = ndvi, y = qres)) +
  geom_point() +
  theme_bw() +
  geom_smooth()

serengeti |>
  mutate(qres = statmod::qresid(m7)) |>
  ggplot(aes(sample = qres)) +
  geom_qq() +
  geom_qq_line() +
  geom_abline(slope = 1, intercept = 0, lty = 2, color = "orange") +
  theme_bw()



m8 <- pscl::zeroinfl(topi.count ~ ndvi + amRivDist +
                       LriskDry + T50 | 1, 
          data = serengeti, dist = "poisson")

summary(m8)

topmodels::rootogram(m8)

serengeti |>
  mutate(qres = qresid_zeroinfl(m8)) |>
  ggplot(aes(x = ndvi, y = qres)) +
  geom_point() +
  theme_bw() +
  geom_smooth()

serengeti |>
  mutate(qres = qresid_zeroinfl(m8)) |>
  ggplot(aes(sample = qres)) +
  geom_qq() +
  geom_qq_line() +
  geom_abline(slope = 1, intercept = 0, lty = 2, color = "orange") +
  theme_bw()





m9 <- pscl::zeroinfl(topi.count ~ ndvi + amRivDist +  
                       LriskDry + T50 | 1, 
                     data = serengeti, dist = "negbin")

summary(m9)

topmodels::rootogram(m9)

serengeti |>
  mutate(qres = qresid_zeroinfl(m9)) |>
  ggplot(aes(x = ndvi, y = qres)) +
  geom_point() +
  theme_bw() +
  geom_smooth()

serengeti |>
  mutate(qres = qresid_zeroinfl(m9)) |>
  ggplot(aes(sample = qres)) +
  geom_qq() +
  geom_qq_line() +
  geom_abline(slope = 1, intercept = 0, lty = 2, color = "orange") +
  theme_bw()






