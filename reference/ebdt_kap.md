# Calculate the weighted Kappa coefficient

This function calculate the Weighted Kappa Coeficient estimator, their
standard error estimated with Wald and Logit confidence interval in a
traverse study.

## Usage

``` r
ebdt_kap(
  s1,
  r1,
  s0,
  r0,
  conflev = 0.95,
  digits = 3,
  c_value = NULL,
  verbose = TRUE
)
```

## Arguments

- s1:

  Non-negative numeric. TP - True positive (cases correctly classified
  as +).

- r1:

  Non-negative numeric. FP - False positives (controls classified as +).

- s0:

  Non-negative numeric. FN - False negatives (cases classified as -).

- r0:

  Non-negative numeric. TN - True negatives (controls classified as -).

- conflev:

  Confidence level (0,1). Default 0.95.

- digits:

  Integer. Number of decimal places. Default 3.

- c_value:

  Optional value for c, within (0, 1). If provided, it is calculated.

- verbose:

  Logical. If TRUE, it prints the execution time. Default is TRUE.

## Value

data.frame, in columns: c_index, Kappa, StdError, CI_Wald_L, CI_Wald_U,
CI_Logit_L, CI_Logit_U

## Details

Evaluating of Binary Diagnostic Test (EBDT)

This function calculates the "Kappa" coefficient weighted by c
(0.1..0.9) with Wald and Logit ICs

## References

Agresti, A., (2002). Categorical Data Analysis. John Wiley and Sons, New
York.

Agresti, A., Coull, B.A., (1998). Approximate is better than ‘exact’ for
interval estimation of binomial proportions. The American Statistician,
52:119 – 126.

Montero-Alonso, M.Á.(2010). Intervalos de confianza y contrastes de
hipótesis para parámetros de tests diagnósticos binarios,
http://hdl.handle.net/10481/4879

Roldán Nofuentes J.A., Luna del Castillo J.D., Montero Alonso, M.A.,
(2009). Confidence intervals of weighted kappa coefficient of a binary
diagnostic test. Communications in Statistics. Simulation and
Computation, 38: 1562 – 1578.

Pepe, M. S. (2003). The statistical evaluation of medical tests for
classification and prediction. Oxford University Press.

Zhou, X.-H., Obuchowski, N. A., y McClish, D. K. (2011). Statistical
Methods in Diagnostic Medicine (2.ª ed.). John Wiley & Sons.

## Examples

``` r
ebdt_kap(40, 5, 10, 45)
#> 
#>  W E I G H T E D   K A P P A   C O E F I C I E N T 
#> ---------------------------------------------------
#> 
#> All Confidence Intervals are at 95 %,
#> 
#>   c_index Kappa StdError CI_Wald_l CI_Wald_u CI_Logit_l CI_Logit_u  Best
#> 1     0.1 0.761    0.079     0.606     0.915      0.576      0.882 Logit
#> 2     0.2 0.745    0.074     0.600     0.889      0.577      0.862 Logit
#> 3     0.3 0.729    0.071     0.591     0.868      0.572      0.845 Logit
#> 4     0.4 0.714    0.070     0.577     0.852      0.561      0.830 Logit
#> 5     0.5 0.700    0.071     0.561     0.839      0.546      0.819 Logit
#> 6     0.6 0.686    0.073     0.542     0.830      0.529      0.810 Logit
#> 7     0.7 0.673    0.077     0.523     0.823      0.510      0.803 Logit
#> 8     0.8 0.660    0.080     0.503     0.818      0.491      0.797 Logit
#> 9     0.9 0.648    0.084     0.483     0.813      0.472      0.792 Logit
```
