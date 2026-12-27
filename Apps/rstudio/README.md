---
site: https://posit.co/products/open-source/rstudio-server/
source: https://github.com/rocker-org/rocker-versioned2
keywords: [rstudio, r, statistics, data science, ide, rocker, quarto]
variables:
  - name: PASSWORD
    group: Login
    default: ""
    description: >-
      Password for the user rstudio. Leave it out to get a random one,
      printed in the app's logs on each start.
  - name: USERID
    group: Login
    default: "1000"
    description: >-
      The user id rstudio runs as.
  - name: ROOT
    group: Login
    default: ""
    description: >-
      Set to true to let rstudio use sudo.
  - name: DISABLE_AUTH
    group: Login
    default: ""
    description: >-
      Set to true to turn the login off. Only do this behind another
      login.
---

# RStudio Server

RStudio Server is the RStudio IDE for R in your browser. Write and run R code, make plots, manage packages and build R Markdown and Quarto documents on your home server. This app uses the Rocker project's image with R and RStudio Server.

## Features

- Full RStudio IDE in the browser
- R console, editor, plots and help
- Install packages from CRAN
- R Markdown and Quarto
- Projects and git

## How to use

1. Open the app's logs in ZimaOS and find the line with the rstudio password.
2. Open http://[ZIMAOS-IP-ADDRESS]:8184 and sign in as rstudio.
3. Start coding in R. Your files stay in /DATA/AppData/rstudio/home.

## Before you install

Open the app's logs after the first start: a password for the user rstudio is made and printed there. To pick your own, set PASSWORD in the app settings. Open http://[ZIMAOS-IP-ADDRESS]:8184 and sign in.
