
#' Evaluating of Binary Diagnostic Test (EBDT)
#' 
#' This function generates graphical summaries of the calculated diagnostic 
#' accuracy measures.
#'
#' @title Graphical Summaries for Evaluating of Binary Diagnostic Test (EBDT)
#'
#' @param x A result object returned by \code{ebdt()}.
#' @param type Character. One of \code{"all"}, \code{"forest"},
#'   \code{"kappa"} or \code{"summary"}.
#' @param panel Character. For forest plots: \code{"accuracy"}, 
#'   \code{"youden"}, \code{"lr"} or \code{"all"}.
#'   For kappa: \code{"wald"}, \code{"logit"},
#'   \code{"compare"} or \code{"all"}.
#' @param study Logical. TRUE for cross-sectional studies and
#'   FALSE for retrospective studies. If omitted, the design
#'   is retrieved from \code{x$study}; otherwise TRUE is assumed.
#' @param abbreviate.labels Logical. Use abbreviated labels.
#' @param las Orientation of axis labels.
#' @param cex.axis Axis text expansion factor.
#' @param cex.lab Axis label expansion factor.
#' @param cex.main Main title expansion factor. 
#' @param main Optional main title.
#' @param ... Additional arguments passed to base graphics.
#'
#' @details
#' The confidence level is automatically retrieved from
#' \code{x$conflev}.
#'
#' @return Invisibly returns \code{x}.
#' 
#' @importFrom graphics abline axis legend lines par points polygon segments text
#' @importFrom grDevices rgb
#'
#' @export
#' @references Agresti, A., (2002). Categorical Data Analysis.
#'        John Wiley and Sons, New York.
#'
#' @references Agresti, A., Coull, B.A., (1998). Approximate is better than 
#'        ‘exact’ for interval estimation of binomial proportions.
#'        The American Statistician, 52:119 – 126.
#'
#' @references Gart, J.J., Nam J., (1988). Aproximate interval estimation of the
#'        ratio of binomial parameters: a review and corrections for skewness.
#'        Biometrics, 44: 323 – 338.
#'
#' @references Montero-Alonso, M.Á.(2010). Intervalos de confianza y contrastes
#'        de hipótesis para parámetros de tests diagnósticos binarios,
#'        http://hdl.handle.net/10481/4879
#'
#' @references Simel D.L., Samsa, G.P., Matchar, D.B., (1991). Likelihood ratios
#'        with confidence: sample size estimation for diagnostic test studies.
#'        J. Clin Epidemiology, 44(8): 763-770.
#'
#' @references Roldán Nofuentes J.A., Luna del Castillo J.D., Montero-Alonso, 
#'        M.A., (2009).Confidence intervals of weighted kappa coefficient of a 
#'        binary diagnostic test. Communications in Statistics. Simulation and 
#'        Computation, 38: 1562 – 1578.
#'
#' @references Pepe, M. S. (2003). The statistical evaluation of medical tests
#'        for classification and prediction. Oxford University Press.
#'
#' @references Zhou, X.-H., Obuchowski, N. A., y McClish, D. K. (2011). 
#'        Statistical Methods in Diagnostic Medicine (2.ª ed.). John Wiley & Sons.
#'        
#' @description Produces graphical summaries of diagnostic accuracy measures
#' calculated by \code{ebdt()}.
#'
#' For cross-sectional studies, the function provides forest plots
#' for sensitivity, specificity, PPV, NPV, Youden Index and
#' likelihood ratios, together with weighted kappa graphics.
#'
#' For retrospective studies, only sensitivity, specificity
#' and likelihood ratio graphics are available.
#' 
#' @examples
#' \dontrun{
#' x <- ebdt(40, 5, 10, 45)
#' ebdt_plot(x)
#'
#' x <- ebdt(40, 5, 10, 45, conflev = 0.90)
#' ebdt_plot(x, type = "forest", panel = "accuracy")
#'
#' xr <- ebdt(40, 5, 10, 45, study = FALSE)
#' ebdt_plot(xr)
#' ebdt_plot(xr, type = "forest", panel = "lr")
#' }

ebdt_plot <- function(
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
) {
  
  # VALIDATION
  type <- match.arg(type)
  
  if (!is.list(x)) {
    stop("'x' must be an object returned by ebdt().")
  }
  
  if (!is.logical(abbreviate.labels) ||
      length(abbreviate.labels) != 1L ||
      is.na(abbreviate.labels)) {
    
    stop("'abbreviate.labels' must be TRUE or FALSE.")
  }
  
  if (!is.null(panel)) {
    
    if (!is.character(panel) ||
        length(panel) != 1L ||
        is.na(panel)) {
      
      stop("'panel' must be a single character string.")
    }
    
    panel <- tolower(panel)
  }
  
  # STUDY DESIGN
  if (missing(study) && !is.null(x$study)) {
    study <- x$study
  }
  
  if (!is.logical(study) ||
      length(study) != 1L ||
      is.na(study)) {
    
    stop("'study' must be TRUE or FALSE.")
  }
  
  retrospective <- !study

  conflev <- x$conflev
  
  if (is.null(conflev) ||
      !is.numeric(conflev) ||
      length(conflev) != 1L ||
      is.na(conflev) ||
      !is.finite(conflev) ||
      conflev <= 0 ||
      conflev >= 1) {
    
    stop(
      "Invalid or missing confidence level in 'x'. ",
      "The ebdt() result must contain a valid 'conflev'."
    )
  }
  
  conf.label <- format(
    conflev * 100,
    trim = TRUE,
    scientific = FALSE
  )
  
  ci.label <- paste0(
    conf.label,
    "% Confidence Interval"
  )
  
  ci.short <- paste0(
    conf.label,
    "% CI"
  )

  # PANEL VALIDATION
  if (type == "forest") {
    
    if (is.null(panel)) {
      panel <- "all"
    }
    
    if (!panel %in% c(
      "accuracy",
      "youden",
      "lr",
      "all"
    )) {
      
      stop("Unknown forest panel.")
    }
  }
  
  if (type == "kappa") {
    
    if (is.null(panel)) {
      panel <- "all"
    }
    
    if (!panel %in% c(
      "wald",
      "logit",
      "compare",
      "all"
    )) {
      
      stop("Unknown kappa panel.")
    }
  }
  
  # RETROSPECTIVE RESTRICTIONS
  if (retrospective) {
    
    if (type == "kappa") {
      
      message(
        "Kappa coefficient cannot be calculated ",
        "in a retrospective study."
      )
      
      return(invisible(x))
    }
    
    message(
      "These are the charts that can be presented ",
      "in a retrospective study."
    )
  }
  
  # GRAPHICAL PARAMETERS
  old.par <- par(no.readonly = TRUE)
  
  on.exit(
    par(old.par),
    add = TRUE
  )
  
  auto_margin <- function(labels) {
    
    if (length(labels) == 0L) {
      return(6)
    }
    
    max_chars <- max(
      nchar(labels),
      na.rm = TRUE
    )
    
    margin <- ceiling(
      max_chars * 0.35
    )
    
    max(
      6,
      min(margin, 10)
    )
  }
  
  
  extract_measure <- function(
    component,
    lower = "ci_lower",
    upper = "ci_upper"
  ) {
    
    obj <- x[[component]]
    
    if (is.null(obj)) {
      
      stop(
        "Component '",
        component,
        "' not found."
      )
    }
    
    required <- c(
      "est",
      lower,
      upper
    )
    
    if (!is.list(obj) ||
        !all(required %in% names(obj))) {
      
      stop(
        "Missing estimate or confidence interval for ",
        component,
        "."
      )
    }
    
    values <- c(
      est = obj[["est"]],
      lwr = obj[[lower]],
      upr = obj[[upper]]
    )
    
    if (!is.numeric(values) ||
        length(values) != 3L ||
        anyNA(values) ||
        any(!is.finite(values))) {
      
      stop(
        "Invalid numerical results for ",
        component,
        "."
      )
    }
    
    if (values["lwr"] > values["upr"]) {
      
      stop(
        "Invalid confidence interval for ",
        component,
        "."
      )
    }
    
    values
  }
  
  # FOREST PLOT
  draw_forest <- function(
    est,
    lwr,
    upr,
    labels,
    title,
    xlim = NULL,
    refline = NULL,
    log.scale = FALSE,
    point.col = "firebrick",
    ci.col = "darkblue"
  ) {
    
    est <- as.numeric(est)
    lwr <- as.numeric(lwr)
    upr <- as.numeric(upr)
    
    n <- length(est)
    
    if (
      n == 0L ||
      length(lwr) != n ||
      length(upr) != n ||
      length(labels) != n
    ) {
      
      stop(
        "Inconsistent forest plot data."
      )
    }
    
    if (any(!is.finite(c(
      est,
      lwr,
      upr
    )))) {
      
      stop(
        "Forest plot contains non-finite values."
      )
    }
    
    if (any(lwr > upr)) {
      
      stop(
        "Invalid confidence interval limits."
      )
    }
    
    if (
      log.scale &&
      any(c(est, lwr, upr) <= 0)
    ) {
      
      stop(
        "Likelihood ratios and confidence limits ",
        "must be positive for logarithmic plots."
      )
    }
    
    ypos <- rev(
      seq_len(n)
    )
    
    par(
      mar = c(
        5,
        auto_margin(labels),
        4,
        4
      )
    )
    
    if (is.null(xlim)) {
      
      if (log.scale) {
        
        xlim <- c(
          min(lwr, est) * 0.80,
          max(upr, est) * 1.25
        )
        
      } else {
        
        xlim <- c(
          min(0, lwr, est),
          max(upr, est) * 1.20
        )
      }
    }
    
    if (
      !all(is.finite(xlim)) ||
      length(xlim) != 2L ||
      xlim[1] >= xlim[2]
    ) {
      
      stop(
        "Invalid x-axis limits."
      )
    }
    
    if (
      log.scale &&
      any(xlim <= 0)
    ) {
      
      stop(
        "Logarithmic x-axis limits must be positive."
      )
    }
    
    plot(
      est,
      ypos,
      
      type = "n",
      
      log = if (log.scale) {
        "x"
      } else {
        ""
      },
      
      xlim = xlim,
      
      ylim = c(
        0.5,
        n + 0.5
      ),
      
      yaxt = "n",
      
      ylab = "",
      
      xlab = paste0(
        "Estimate (",
        ci.label,
        ")"
      ),
      
      main = if (is.null(main)) {
        title
      } else {
        main
      },
      
      las = las,
      
      cex.axis = cex.axis,
      
      cex.lab = cex.lab,
      
      cex.main = cex.main,
      
      ...
    )
    
    axis(
      side = 2,
      
      at = ypos,
      
      labels = labels,
      
      las = 1,
      
      font = 2,
      
      cex.axis = cex.axis
    )
    
    if (!is.null(refline)) {
      
      abline(
        v = refline,
        lty = 2,
        col = "grey60"
      )
    }
    
    segments(
      lwr,
      ypos,
      upr,
      ypos,
      lwd = 2,
      col = ci.col
    )
    
    points(
      est,
      ypos,
      pch = 19,
      cex = 1.3,
      col = point.col
    )
    
    txt <- sprintf(
      "%.3f [%.3f, %.3f]",
      est,
      lwr,
      upr
    )
    
    text.x <- if (log.scale) {
      
      upr * 1.04
      
    } else {
      
      upr + diff(xlim) * 0.02
    }
    
    text(
      x = text.x,
      y = ypos,
      labels = txt,
      pos = 4,
      cex = 0.75,
      xpd = TRUE
    )
  }
  
  # ACCURACY PANEL
  forest_accuracy <- function() {
    
    components <- c(
      "Sensitivity",
      "Specificity"
    )
    
    # Predictive values only for cross-sectional studies.
    
    if (!retrospective) {
      
      components <- c(
        components,
        "PPV",
        "NPV"
      )
    }
    
    labels <- if (abbreviate.labels) {
      
      if (retrospective) {
        
        c(
          "Se",
          "Sp"
        )
        
      } else {
        
        c(
          "Se",
          "Sp",
          "PPV",
          "NPV"
        )
      }
      
    } else {
      
      if (retrospective) {
        
        c(
          "Sensitivity",
          "Specificity"
        )
        
      } else {
        
        c(
          "Sensitivity",
          "Specificity",
          "PPV",
          "NPV"
        )
      }
    }
    
    values <- do.call(
      rbind,
      lapply(
        components,
        extract_measure
      )
    )
    
    draw_forest(
      est = values[, "est"],
      lwr = values[, "lwr"],
      upr = values[, "upr"],
      labels = labels,
      title = "Accuracy Measures",
      xlim = c(0, 1.15),
      refline = 0.80
    )
  }
  
  # YOUDEN PANEL
  forest_youden <- function() {
    
    values <- extract_measure(
      "Youden_Index"
    )
    
    draw_forest(
      est = values["est"],
      lwr = values["lwr"],
      upr = values["upr"],
      labels = "Youden Index",
      title = "Youden Index",
      xlim = c(-1, 1),
      refline = 0
    )
  }
  
  # LIKELIHOOD RATIOS PANEL
  forest_lr <- function() {
    
    plr <- extract_measure(
      "PLR",
      lower = "simel_ci_lower",
      upper = "simel_ci_upper"
    )
    
    nlr <- extract_measure(
      "NLR",
      lower = "simel_ci_lower",
      upper = "simel_ci_upper"
    )
    
    values <- rbind(
      plr,
      nlr
    )
    
    draw_forest(
      est = values[, "est"],
      lwr = values[, "lwr"],
      upr = values[, "upr"],
      labels = c("LR+", "LR-"),
      title = "Likelihood Ratios",
      refline = 1,
      log.scale = TRUE,
      point.col = "darkred",
      ci.col = "darkgreen"
    )
  }
  
  # WEIGHTED KAPPA
  wk <- NULL
  
  if (
    !retrospective &&
    type %in% c(
      "all",
      "summary",
      "kappa"
    )
  ) {
    
    wk <- x$Weighted_Kappa
    
    if (is.null(wk)) {
      
      stop(
        "Component 'Weighted_Kappa' not found."
      )
    }
    
    required <- c(
      "c_index",
      "Kappa",
      "CI_Wald_l",
      "CI_Wald_u",
      "CI_Logit_l",
      "CI_Logit_u"
    )
    
    if (
      !is.list(wk) ||
      !all(required %in% names(wk))
    ) {
      
      stop(
        "Incomplete Weighted_Kappa component."
      )
    }
  }

  # DRAW KAPPA
  draw_kappa <- function(
    method = c(
      "wald",
      "logit",
      "compare"
    )
  ) {
    
    method <- match.arg(method)
    
    if (is.null(wk)) {
      
      stop(
        "Weighted Kappa results are unavailable."
      )
    }
    
    if (method == "wald") {
      
      lower <- wk$CI_Wald_l
      upper <- wk$CI_Wald_u
      
      title <- paste0(
        "Weighted Kappa (Wald ",
        ci.short,
        ")"
      )
      
    } else if (method == "logit") {
      
      lower <- wk$CI_Logit_l
      upper <- wk$CI_Logit_u
      
      title <- paste0(
        "Weighted Kappa (Logit ",
        ci.short,
        ")"
      )
      
    } else {
      
      lower <- c(
        wk$CI_Wald_l,
        wk$CI_Logit_l
      )
      
      upper <- c(
        wk$CI_Wald_u,
        wk$CI_Logit_u
      )
      
      title <- paste0(
        "Wald versus Logit (",
        ci.short,
        ")"
      )
    }
    
    ylim <- range(
      c(
        lower,
        upper,
        wk$Kappa
      ),
      finite = TRUE
    )
    
    plot(
      wk$c_index,
      wk$Kappa,
      
      type = "n",
      
      ylim = ylim,
      
      xlab = "Relative Cost Weight (c)",
      
      ylab = "Weighted Kappa",
      
      main = if (is.null(main)) {
        title
      } else {
        main
      },
      
      las = las,
      
      cex.axis = cex.axis,
      
      cex.lab = cex.lab,
      
      cex.main = cex.main,
      
      ...
    )
    
    add_band <- function(
    lower,
    upper,
    colour
    ) {
      
      polygon(
        c(
          wk$c_index,
          rev(wk$c_index)
        ),
        
        c(
          lower,
          rev(upper)
        ),
        
        col = colour,
        
        border = NA
      )
    }
    
    if (
      method %in% c(
        "wald",
        "compare"
      )
    ) {
      
      add_band(
        wk$CI_Wald_l,
        wk$CI_Wald_u,
        rgb(1, 0, 0, 0.25)
      )
    }
    
    if (
      method %in% c(
        "logit",
        "compare"
      )
    ) {
      
      add_band(
        wk$CI_Logit_l,
        wk$CI_Logit_u,
        rgb(0, 0, 1, 0.25)
      )
    }
    
    line.col <- switch(
      method,
      wald = "darkred",
      logit = "navy",
      compare = "black"
    )
    
    lines(
      wk$c_index,
      wk$Kappa,
      col = line.col,
      lwd = 3
    )
    
    if (method == "compare") {
      
      legend(
        "bottomleft",
        
        legend = c(
          "Wald CI",
          "Logit CI"
        ),
        
        fill = c(
          rgb(1, 0, 0, 0.25),
          rgb(0, 0, 1, 0.25)
        ),
        
        bty = "n"
      )
      
    } else {
      
      legend(
        "bottomleft",
        
        legend = if (method == "wald") {
          paste0(
            conf.label,
            "% Wald CI"
          )
        } else {
          paste0(
            conf.label,
            "% Logit CI"
          )
        },
        
        fill = if (method == "wald") {
          rgb(1, 0, 0, 0.25)
        } else {
          rgb(0, 0, 1, 0.25)
        },
        
        bty = "n"
      )
    }
  }
  
  # PANEL LAYOUT
  draw_panels <- function(functions) {
    
    n <- length(functions)
    
    if (n == 1L) {
      
      par(
        mfrow = c(1, 1)
      )
      
    } else if (n == 2L) {
      
      par(
        mfrow = c(1, 2)
      )
      
    } else if (n == 3L) {
      
      par(
        mfrow = c(1, 3)
      )
      
    } else if (n == 6L) {
      
      par(
        mfrow = c(2, 3)
      )
      
    } else {
      
      nr <- ceiling(
        sqrt(n)
      )
      
      nc <- ceiling(
        n / nr
      )
      
      par(
        mfrow = c(
          nr,
          nc
        )
      )
    }
    
    for (fun in functions) {
      fun()
    }
  }
  
  # DISPATCH
  if (type == "forest") {
    
    if (panel == "accuracy") {
      
      draw_panels(
        list(
          forest_accuracy
        )
      )
      
    } else if (panel == "youden") {
      
      # Youden is available for both study designs.
      
      draw_panels(
        list(
          forest_youden
        )
      )
      
    } else if (panel == "lr") {
      
      draw_panels(
        list(
          forest_lr
        )
      )
      
    } else if (panel == "all") {
      
      draw_panels(
        list(
          forest_accuracy,
          forest_youden,
          forest_lr
        )
      )
    }
    
  } else if (type == "kappa") {
    
    if (panel == "wald") {
      
      draw_panels(
        list(
          function() draw_kappa("wald")
        )
      )
      
    } else if (panel == "logit") {
      
      draw_panels(
        list(
          function() draw_kappa("logit")
        )
      )
      
    } else if (panel == "compare") {
      
      draw_panels(
        list(
          function() draw_kappa("compare")
        )
      )
      
    } else if (panel == "all") {
      
      draw_panels(
        list(
          function() draw_kappa("wald"),
          function() draw_kappa("logit"),
          function() draw_kappa("compare")
        )
      )
    }
    
  } else if (type %in% c(
    "summary",
    "all"
  )) {
    
    if (retrospective) {
      
      # Retrospective:
      # Accuracy (Se, Sp), Youden and LR.
      
      draw_panels(
        list(
          forest_accuracy,
          forest_youden,
          forest_lr
        )
      )
      
    } else {

      draw_panels(
        list(
          forest_accuracy,
          forest_youden,
          forest_lr,
          function() draw_kappa("wald"),
          function() draw_kappa("logit"),
          function() draw_kappa("compare")
        )
      )
    }
  }
  
  invisible(x)
}

