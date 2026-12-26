# FIFA World Cup | Match outcomes and scoring

ALY6015 team analysis by Yi Zhang, Yifei Huang and Qingxi Liu.

[Read the R Markdown analysis](analysis.Rmd)

## Which results were hardest to classify?

Of 190 draws, the model identified 52 correctly and labeled 112 as home wins. This gap is easy to miss in the overall accuracy.

We used halftime scores, year and attendance to classify 850 records. The multinomial model identified 85.4% of home wins but only 27.4% of draws. Its 66.7% overall accuracy was measured on training records. A later tournament would make a useful holdout.

Ridge and LASSO used cross-validation for penalty selection. Training RMSE was 1.337 and 1.343 goals respectively. Sparse stage counts limit interpretation of the chi-square approximation.

## Reproduction

Place WorldCupMatches.csv, WorldCupPlayers.csv and WorldCups.csv alongside analysis.Rmd. These inputs were not bundled. Knit to HTML with RStudio and tidyverse, glmnet, nnet, caret, corrplot, knitr and rmarkdown installed.

[Explore my portfolio](https://yifei0127.github.io/#football) · Yifei Huang · Northeastern University
