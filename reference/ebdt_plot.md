# Graphical Summaries for Evaluating of Binary Diagnostic Test (EBDT)

Produces graphical summaries of diagnostic accuracy measures calculated
by
[`ebdt()`](https://migmontal.github.io/ebdt-website/reference/ebdt.md).

For cross-sectional studies, the function provides forest plots for
sensitivity, specificity, PPV, NPV, Youden Index and likelihood ratios,
together with weighted kappa graphics.

For retrospective studies, only sensitivity, specificity and likelihood
ratio graphics are available.

## Usage

``` r
ebdt_plot(
  x,
  type = c("all", "forest", "kappa", "summary"),
  panel = NULL,
  study = TRUE,
  abbreviate.labels = FALSE,
  las = 1,
  cex.axis = 0.9,
  cex.lab = 1,
  cex.main = 1,
  main = NULL,
  ...
)
```

## Arguments

- x:

  A result object returned by
  [`ebdt()`](https://migmontal.github.io/ebdt-website/reference/ebdt.md).

- type:

  Character. One of `"all"`, `"forest"`, `"kappa"` or `"summary"`.

- panel:

  Character. For forest plots: `"accuracy"`, `"youden"`, `"lr"` or
  `"all"`. For kappa: `"wald"`, `"logit"`, `"compare"` or `"all"`.

- study:

  Logical. TRUE for cross-sectional studies and FALSE for retrospective
  studies. If omitted, the design is retrieved from `x$study`; otherwise
  TRUE is assumed.

- abbreviate.labels:

  Logical. Use abbreviated labels.

- las:

  Orientation of axis labels.

- cex.axis:

  Axis text expansion factor.

- cex.lab:

  Axis label expansion factor.

- cex.main:

  Main title expansion factor.

- main:

  Optional main title.

- ...:

  Additional arguments passed to base graphics.

## Value

Invisibly returns `x`.

## Details

Evaluating of Binary Diagnostic Test (EBDT)

This function generates graphical summaries of the calculated diagnostic
accuracy measures.

The confidence level is automatically retrieved from `x$conflev`.

## References

Agresti, A., (2002). Categorical Data Analysis. John Wiley and Sons, New
York.

Agresti, A., Coull, B.A., (1998). Approximate is better than ‘exact’ for
interval estimation of binomial proportions. The American Statistician,
52:119 – 126.

Gart, J.J., Nam J., (1988). Aproximate interval estimation of the ratio
of binomial parameters: a review and corrections for skewness.
Biometrics, 44: 323 – 338.

Montero-Alonso, M.Á.(2010). Intervalos de confianza y contrastes de
hipótesis para parámetros de tests diagnósticos binarios,
http://hdl.handle.net/10481/4879

Simel D.L., Samsa, G.P., Matchar, D.B., (1991). Likelihood ratios with
confidence: sample size estimation for diagnostic test studies. J. Clin
Epidemiology, 44(8): 763-770.

Roldán Nofuentes J.A., Luna del Castillo J.D., Montero-Alonso, M.A.,
(2009).Confidence intervals of weighted kappa coefficient of a binary
diagnostic test. Communications in Statistics. Simulation and
Computation, 38: 1562 – 1578.

Pepe, M. S. (2003). The statistical evaluation of medical tests for
classification and prediction. Oxford University Press.

Zhou, X.-H., Obuchowski, N. A., y McClish, D. K. (2011). Statistical
Methods in Diagnostic Medicine (2.ª ed.). John Wiley & Sons.

## Examples

``` r
if (FALSE) { # \dontrun{
x <- ebdt(40, 5, 10, 45)
ebdt_plot(x)

x <- ebdt(40, 5, 10, 45, conflev = 0.90)
ebdt_plot(x, type = "forest", panel = "accuracy")

xr <- ebdt(40, 5, 10, 45, study = FALSE)
ebdt_plot(xr)
ebdt_plot(xr, type = "forest", panel = "lr")
} # }
```
