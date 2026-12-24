library(shiny)
library(bslib)
library(bsicons)
library(shinydashboard)
library(tidyverse)
library(highcharter)
library(shinyWidgets)
library(DT)
library(shinyalert)
library(readxl)
library(ebdt)


HAS_READXL <- requireNamespace("readxl", quietly = TRUE)

METRICS_ALL <- list(
  "Sensibility (Se)" = "ebdt_se",
  "Specificity (Sp)" = "ebdt_sp",
  "Positive Predictive Value (PPV)" = "ebdt_ppv",
  "Negative Predictive Value (NPV)" = "ebdt_npv",
  "Positive Likelihood Ratio (PLR)" = "ebdt_plr",
  "Negative Likelihood Ratio (NLR)" = "ebdt_nlr",
  "Youden Index (You)" = "ebdt_you",
  "Prevalence (Prev)" = "ebdt_prev",
  "Weighted Kappa (Kap)" = "ebdt_kap"
)

METRICS_RETRO <- METRICS_ALL[c(
  "Sensibility (Se)",
  "Specificity (Sp)",
  "Positive Likelihood Ratio (PLR)",
  "Negative Likelihood Ratio (NLR)",
  "Youden Index (You)"
)]

custom_theme <- bs_theme(
  version = 5,
  preset = "flatly",
  primary = "#0D6EFD",
  secondary = "#6C757D",
  success = "#198754",
  info = "#0DCAF0",
  warning = "#FFC107",
  danger = "#DC3545"
)

ui <- page_navbar(
  
  title = "Evaluating Binary Diagnostic Tests - EBDT",
  
  theme = custom_theme,
  
  window_title = "EBDT - Binary Diagnostic Test Evaluation",
  
  tags$head(
    tags$style(HTML("
      .nav-tabs .nav-link.active {
        background-color: #DC3545 !important;
        border-color: #DC3545 !important;
        color: white !important;
      }

      .nav-tabs .nav-link {
        color: #333 !important;
      }

      .nav-tabs .nav-link:hover {
        border-color: #DC3545 !important;
      }

      .navbar-nav .nav-link {
        color: #A8E6B2 !important;
      }

      .navbar-nav .nav-link.active {
        color: white !important;
        background-color: #0D6EFD !important;
        border-radius: 0.375rem;
      }
    "))
  ),
  
  nav_panel(
    
    "Info",
    
    icon = bs_icon("info-circle"),
    
    div(
      style = "
        background-color: #E3F6F5;
        padding: 15px;
        border-radius: 5px;
        margin-bottom: 10px;
      ",
      
      card_header(
        strong(bs_icon("book"), " About EBDT")
      )
    ),
    
    div(
      style = "
        background-color: #f0f0f0;
        padding: 15px;
        border-radius: 5px;
        margin-bottom: 10px;
      ",
      
      p(
        tags$code("ebdt"),
        
        " Shiny app evaluates the quality of a binary diagnostic
        test under complete verification.

        It computes point estimates and confidence intervals for sensitivity, 
        specificity, Youden index, positive and negative predictive values,
        positive and negative likelihood ratios, weighted kappa coefficient and 
        disease prevalence using the ", tags$code("ebdt"), " library."
      )
    ),
    
    div(
      style = "
        background-color: #E3F6F5;
        padding: 15px;
        border-radius: 5px;
        margin-bottom: 10px;
      ",
      
      card_header(
        strong(bs_icon("people"), " Authors")
      )
    ),
    
    div(
      style = "
        background-color: #f0f0f0;
        padding: 15px;
        border-radius: 5px;
        margin-bottom: 10px;
      ",
      
      tags$p(
        tags$b("Miguel Ángel Montero-Alonso"),
        
        tags$a(
          "ORCID",
          href = "https://orcid.org/0000-0002-1214-9035",
          target = "_blank"
        )
      ),
      
      tags$p(
        tags$b("Juan de Dios Luna del Castillo"),
        
        tags$a(
          "ORCID",
          href = "https://orcid.org/0000-0002-1854-4968",
          target = "_blank"
        )
      ),
      
      tags$p(
        tags$a(
          "Department of Statistics and Operational Research",
          href = "https://estadistica.ugr.es",
          target = "_blank"
        ),
        
        tags$br(),
        
        tags$a(
          "University of Granada",
          href = "https://www.ugr.es/",
          target = "_blank"
        )
      )
    ),
    
    div(
      style = "
        background-color: #E3F6F5;
        padding: 15px;
        border-radius: 5px;
        margin-bottom: 10px;
      ",
      
      card_header(
        strong(bs_icon("bookmark"), " References")
      )
    ),
    
    div(
      style = "
        background-color: #f0f0f0;
        padding: 15px;
        border-radius: 5px;
        margin-bottom: 10px;
      ",
      
      tags$ul(
        style = "font-size: 0.95em; line-height: 1.6;",
        
        tags$li(
          "Agresti, A. (2002). Categorical Data Analysis.
          John Wiley and Sons, New York."
        ),
        
        tags$li(
          "Agresti, A., Coull, B.A. (1998).
          Approximate is better than 'exact' for interval
          estimation of binomial proportions.
          The American Statistician, 52:119–126."
        ),
        
        tags$li(
          "Gart, J.J., Nam J. (1988).
          Approximate interval estimation of the ratio
          of binomial parameters.
          Biometrics, 44:323–338."
        ),
        
        tags$li(
          "Montero-Alonso, M.Á. (2010).
          Intervalos de confianza y contrastes de hipótesis
          para parámetros de tests diagnósticos binarios.
          Doctoral Thesis."
        ),
        
        tags$li(
          "Simel D.L., Samsa G.P., Matchar D.B. (1991).
          Likelihood ratios with confidence.
          J. Clin. Epidemiology, 44(8):763–770."
        ),
        
        tags$li(
          "Roldán Nofuentes J.A.,
          Luna del Castillo J.D.,
          Montero Alonso M.A. (2009).
          Confidence intervals of weighted kappa coefficient.
          Communications in Statistics, 38:1562–1578."
        ),
        
        tags$li(
          "Pepe, M.S. (2003).
          The statistical evaluation of medical tests
          for classification and prediction.
          Oxford University Press."
        ),
        
        tags$li(
          "Zhou, X.-H., Obuchowski, N.A.,
          McClish, D.K. (2011).
          Statistical Methods in Diagnostic Medicine.
          John Wiley & Sons."
        )
      )
    )
  ),

  nav_panel(
    
    "Calculate",
    
    layout_sidebar(
      
      sidebar = sidebar(
        
        title = "Input Parameters",
        
        open = "desktop",
        
        card(
          
          card_header(strong(bs_icon("table"), " Contingency Table Data")),
          
          fileInput("excel_file", "Upload Excel file (.xlsx)", 
            accept = c(".xlsx", ".xls")),
          
          tags$small("Or enter data manually:", class = "d-block mb-3"),
          
          numericInput("s1", "True Positive (TP):", value = 40),
          
          numericInput("r1", "False Positive (FP):", value = 5),
          
          numericInput("s0", "False Negative (FN):", value = 10),
          
          numericInput("r0", "True Negative (TN):", value = 45),
          
          numericInput("conflev", "Confidence level:", value = 0.95, 
            min = 0.50, max = 0.999, step = 0.01),
          
          numericInput("digits", "Number of decimals:", value = 3,
            min = 0, max = 10, step = 1),
          
          # c_value is optional. Empty input means NULL.
          
          numericInput("c_value", 
            "Exact value for weighted kappa coefficient (optional):",
            value = NA_real_, min = 0.001, max = 0.999, step = 0.001),
          
          tags$small(
            "Leave empty to calculate Kappa using the default c values (0.1 to 0.9).",
            class = "text-muted"
          )
        ),
        
        br(),
        
        card(
          
          card_header(strong(bs_icon("gear"), " Analysis Options")),
          
          selectInput("target1", "Study Type:", choices = c(
              "Cross-sectional","Retrospective")),
          
          selectInput("target2", "Parameters to Calculate:", choices = c(
              "All", names(METRICS_ALL)))
        ),
        
        br(),
        
        card(
          
          card_header(strong(bs_icon("download"), " Export Options")),
          
          checkboxInput("export_check", "Export results to TXT?", value = FALSE),
          
          conditionalPanel(condition = "input.export_check == true",
            
            br(),
            
            downloadButton("downloadData", "Download result.txt", 
              class = "btn-success w-100"))
        ),
        
        br(),
        
        actionButton("run", label = "Calculate", class = "btn-primary w-100")),
      
      navset_card_tab(
        
        nav_panel(
          
          "Contingency Table",
          
          icon = bs_icon("grid-1x2"),
          
          card(
            full_screen = TRUE,
            
            card_header(
              strong("2x2 Contingency Table")
            ),
            
            DTOutput("contingency_table_dt")
          )
        ),
        
        nav_panel(
          
          "Results",
          
          icon = bs_icon("bar-chart"),
          
          card(
            
            full_screen = TRUE,
            
            card_header(
              strong("Analysis Results")
            ),
            
            tags$div(
              style = "
                background-color: #f8f9fa;
                padding: 15px;
                border-radius: 5px;
                font-family: 'Courier New', monospace;
                font-size: 0.9em;
                max-height: 600px;
                overflow-y: auto;
                line-height: 1.6;
              ",
              
              verbatimTextOutput("consola")
            ),
            
            br(),
            
            uiOutput("kappa_table_ui")
          )
        ),
        
        nav_panel(
          
          "History",
          
          icon = bs_icon("clock-history"),
          
          card(
            
            full_screen = TRUE,
            
            card_header(
              strong("Calculation History")
            ),
            
            DTOutput("history_table"),
            
            br(),
            
            actionButton(
              "clear_history",
              "Clear History",
              class = "btn-warning btn-sm"
            )
          )
        )
      )
    )
  ),

  nav_panel(
    
    "Plot",
    
    icon = bs_icon("graph-up"),
    
    layout_sidebar(
      
      sidebar = sidebar(
        
        title = "Plot options",
        
        checkboxInput(
          "plot_forest",
          "Forest Plot",
          FALSE
        ),
        
        conditionalPanel(
          
          condition = "input.plot_forest == true",
          
          checkboxGroupInput(
            
            "forest_panels",
            
            "Forest Plot Panels",
            
            choices = c(
              "Accuracy" = "accuracy",
              "Youden" = "youden",
              "Likelihood Ratios" = "lr",
              "All (joint plot)" = "all"
            )
          )
        ),
        
        tags$hr(),
        
        checkboxInput(
          "plot_kappa",
          "IC Kappa",
          FALSE
        ),
        
        conditionalPanel(
          
          condition = "input.plot_kappa == true",
          
          checkboxGroupInput(
            
            "kappa_panels",
            
            "IC Kappa Panels",
            
            choices = c(
              "IC Wald" = "wald",
              "IC Logit" = "logit",
              "Compare (overlaid intervals)" = "compare"
            )
          )
        ),
        
        actionButton(
          "generate_plots",
          "Generate plots",
          class = "btn-primary w-100"
        )
      ),
      
      div(
        
        style = "
          height:85vh;
          overflow-y:auto;
          padding:15px;
        ",
        
        uiOutput("plot_gallery")
      )
    )
  )
)

server <- function(input, output, session) {

  empty_history <- function() {
    
    data.frame(
      Timestamp = character(),
      StudyType = character(),
      TP = numeric(),
      FP = numeric(),
      FN = numeric(),
      TN = numeric(),
      ConfLevel = numeric(),
      CValue = numeric(),
      Digits = numeric(),
      Parameters = character(),
      stringsAsFactors = FALSE
    )
  }
  
  history_data <- reactiveVal(
    empty_history()
  )
  
  last_result <- reactiveVal(NULL)

  get_optional_c_value <- function(value) {
    
    if (
      is.null(value) ||
      length(value) == 0L ||
      (length(value) == 1L && is.na(value))
    ) {
      
      return(NULL)
    }
    
    if (
      !is.numeric(value) ||
      length(value) != 1L ||
      !is.finite(value) ||
      value <= 0 ||
      value >= 1
    ) {
      
      stop(
        "c_value must be strictly between 0 and 1."
      )
    }
    
    value
  }

  validate_inputs <- function() {
    
    vals <- c(
      input$s1,
      input$r1,
      input$s0,
      input$r0
    )
    
    if (
      length(vals) != 4L ||
      anyNA(vals) ||
      any(!is.finite(vals))
    ) {
      stop("Please fill all contingency table fields.")
    }
    
    if (any(vals < 0)) {
      stop("All contingency table values must be non-negative.")
    }
    
    if (any(vals != floor(vals))) {
      stop("Contingency table values must be integers.")
    }
    
    if (
      input$s1 + input$s0 <= 0 ||
      input$r1 + input$r0 <= 0
    ) {
      stop(
        "Both disease groups must contain at least one observation."
      )
    }
    
    if (
      length(input$conflev) != 1L ||
      is.na(input$conflev) ||
      !is.finite(input$conflev) ||
      input$conflev <= 0 ||
      input$conflev >= 1
    ) {
      stop("Confidence level must be between 0 and 1.")
    }
    
    if (
      length(input$digits) != 1L ||
      is.na(input$digits) ||
      !is.finite(input$digits) ||
      input$digits < 0 ||
      input$digits != floor(input$digits)
    ) {
      stop("Number of decimals must be a non-negative integer.")
    }
    
    # Validate c_value only if provided.
    get_optional_c_value(input$c_value)
    
    invisible(TRUE)
  }

  observeEvent(input$target1, {
    
    choices <- if (
      identical(input$target1, "Retrospective")
    ) {
      
      c("All", names(METRICS_RETRO))
      
    } else {
      
      c("All", names(METRICS_ALL))
    }
    
    updateSelectInput(
      session,
      "target2",
      choices = choices,
      selected = "All"
    )
  })

  read_2x2_from_file <- function(path, original_name) {
    
    ext <- tolower(
      tools::file_ext(original_name)
    )
    
    if (!ext %in% c("xlsx", "xls")) {
      stop("Only Excel files (.xlsx or .xls) are supported.")
    }
    
    if (!HAS_READXL) {
      stop("Package 'readxl' is not installed.")
    }
    
    raw <- readxl::read_excel(
      path,
      col_names = FALSE
    )
    
    nr <- nrow(raw)
    nc <- ncol(raw)
    
    if (nr != 2L || nc != 2L) {
      
      stop(
        sprintf(
          "Need 2x2 table, found %d row(s) x %d col(s).",
          nr,
          nc
        )
      )
    }
    
    cells <- c(
      suppressWarnings(as.numeric(raw[[1]][1])),
      suppressWarnings(as.numeric(raw[[2]][1])),
      suppressWarnings(as.numeric(raw[[1]][2])),
      suppressWarnings(as.numeric(raw[[2]][2]))
    )
    
    if (
      length(cells) != 4L ||
      anyNA(cells) ||
      any(!is.finite(cells))
    ) {
      stop("All four cells must contain numeric values.")
    }
    
    if (any(cells < 0)) {
      stop("All cell values must be non-negative.")
    }
    
    if (any(cells != floor(cells))) {
      stop("All cell values must be integers.")
    }
    
    list(
      s1 = cells[1],
      r1 = cells[2],
      s0 = cells[3],
      r0 = cells[4]
    )
  }
  
  observeEvent(input$excel_file, {
    
    req(input$excel_file)
    
    tryCatch({
      
      vals <- read_2x2_from_file(
        input$excel_file$datapath,
        input$excel_file$name
      )
      
      updateNumericInput(
        session,
        "s1",
        value = vals$s1
      )
      
      updateNumericInput(
        session,
        "r1",
        value = vals$r1
      )
      
      updateNumericInput(
        session,
        "s0",
        value = vals$s0
      )
      
      updateNumericInput(
        session,
        "r0",
        value = vals$r0
      )
      
      showNotification(
        "Table loaded successfully. Click Calculate to run.",
        type = "message",
        duration = 5
      )
      
    }, error = function(e) {
      
      showNotification(
        paste("Error:", conditionMessage(e)),
        type = "error",
        duration = 10
      )
      
    })
  })
  
  get_parameters <- function() {
    
    validate_inputs()
    
    list(
      s1 = input$s1,
      r1 = input$r1,
      s0 = input$s0,
      r0 = input$r0,
      conflev = input$conflev,
      digits = as.integer(input$digits),
      
      # NULL when no custom value is requested.
      c_value = get_optional_c_value(input$c_value),
      
      study = identical(
        input$target1,
        "Cross-sectional"
      ),
      
      study_label = input$target1,
      
      target = input$target2
    )
  }

  calculate_results <- function(p) {
    
    is_cross <- p$study
    
    if (identical(p$target, "All")) {
      
      func_name <- "ebdt"
      
    } else {
      
      func_name <- METRICS_ALL[[p$target]]
    }
    
    if (
      is.null(func_name) ||
      length(func_name) != 1L
    ) {
      stop("Unknown parameter selected.")
    }
    
    if (
      !is_cross &&
      !identical(func_name, "ebdt") &&
      !func_name %in% unlist(
        METRICS_RETRO,
        use.names = FALSE
      )
    ) {
      stop(
        "This parameter is not available in a retrospective study."
      )
    }
    
    args <- list(
      s1 = p$s1,
      r1 = p$r1,
      s0 = p$s0,
      r0 = p$r0,
      conflev = p$conflev,
      digits = p$digits
    )
    
    if (identical(func_name, "ebdt")) {
      
      args$study <- is_cross
      
      args$c_value <- if (is_cross) {
        p$c_value
      } else {
        NULL
      }
      
      args$verbose <- TRUE
      args$print_table <- TRUE
      args$quiet <- FALSE
    }
    
    if (identical(func_name, "ebdt_kap")) {
      
      args$c_value <- p$c_value
      args$verbose <- TRUE
    }
    
    fun <- getExportedValue(
      "ebdt",
      func_name
    )
    
    result_object <- NULL
    
    result_text <- capture.output({
      
      result_object <- do.call(
        fun,
        args
      )
    })
    
    # Extract weighted kappa results.
    kappa_table <- NULL
    
    if (identical(func_name, "ebdt_kap")) {
      
      kappa_table <- result_object
    }
    
    if (
      identical(func_name, "ebdt") &&
      is_cross &&
      is.list(result_object)
    ) {
      
      kappa_table <- result_object$Weighted_Kappa
    }
    
    if (is.data.frame(kappa_table)) {
      
      has_kappa_table <- any(
        grepl(
          "c_index",
          result_text,
          fixed = TRUE
        )
      )
      
      if (!has_kappa_table) {
        
        result_text <- c(
          result_text,
          "",
          "WEIGHTED KAPPA COEFFICIENT",
          "--------------------------",
          capture.output(
            print(kappa_table)
          )
        )
      }
    }
    
    if (!length(result_text)) {
      
      result_text <- capture.output(
        print(result_object)
      )
    }
    
    list(
      params = p,
      object = result_object,
      text = paste(
        result_text,
        collapse = "\n"
      ),
      kappa = kappa_table,
      timestamp = Sys.time()
    )
  }

  observeEvent(input$run, {
    
    tryCatch({
      
      p <- get_parameters()
      
      result <- calculate_results(p)
      
      last_result(result)
      
      new_row <- data.frame(
        
        Timestamp = format(
          result$timestamp,
          "%Y-%m-%d %H:%M:%S"
        ),
        
        StudyType = p$study_label,
        
        TP = p$s1,
        FP = p$r1,
        FN = p$s0,
        TN = p$r0,
        
        ConfLevel = p$conflev,
        
        CValue = if (
          p$study &&
          !is.null(p$c_value)
        ) {
          
          p$c_value
          
        } else {
          
          NA_real_
        },
        
        Digits = p$digits,
        
        Parameters = p$target,
        
        stringsAsFactors = FALSE
      )
      
      updated_history <- rbind(
        new_row,
        history_data()
      )
      
      if (nrow(updated_history) > 50) {
        
        updated_history <- updated_history[
          1:50,
          ,
          drop = FALSE
        ]
      }
      
      history_data(
        updated_history
      )
      
    }, error = function(e) {
      
      showNotification(
        paste(
          "Error calculating results:",
          conditionMessage(e)
        ),
        type = "error",
        duration = 10
      )
      
    })
  })
  
  output$consola <- renderText({
    
    result <- last_result()
    
    if (is.null(result)) {
      
      return(
        "Click Calculate to display the results."
      )
    }
    
    result$text
  })

  output$kappa_table_ui <- renderUI({
    
    result <- last_result()
    
    if (
      is.null(result) ||
      !is.data.frame(result$kappa)
    ) {
      
      return(NULL)
    }
    
    c_value_text <- if (
      is.null(result$params$c_value)
    ) {
      
      "Default c values: 0.1 to 0.9"
      
    } else {
      
      sprintf(
        "Requested c_value: %.*f",
        max(3L, result$params$digits),
        result$params$c_value
      )
    }
    
    tagList(
      
      tags$h4(
        "Weighted Kappa Results"
      ),
      
      tags$p(
        c_value_text
      ),
      
      DTOutput("kappa_results_dt")
    )
  })
  
  output$kappa_results_dt <- renderDT({
    
    result <- req(
      last_result()
    )
    
    req(
      is.data.frame(result$kappa)
    )
    
    datatable(
      
      result$kappa,
      
      rownames = FALSE,
      
      options = list(
        dom = "t",
        paging = FALSE,
        searching = FALSE,
        ordering = FALSE,
        info = FALSE,
        columnDefs = list(
          list(
            className = "dt-center",
            targets = "_all"
          )
        )
      ),
      
      selection = "none"
    )
    
  }, server = FALSE)
  
  output$contingency_table_dt <- renderDT({
    
    req(
      input$s1,
      input$r1,
      input$s0,
      input$r0
    )
    
    row_totals <- c(
      input$s1 + input$r1,
      input$s0 + input$r0
    )
    
    col_totals <- c(
      input$s1 + input$s0,
      input$r1 + input$r0
    )
    
    grand_total <-
      input$s1 +
      input$r1 +
      input$s0 +
      input$r0
    
    final_data <- rbind(
      
      c(
        input$s1,
        input$r1,
        row_totals[1]
      ),
      
      c(
        input$s0,
        input$r0,
        row_totals[2]
      ),
      
      c(
        col_totals[1],
        col_totals[2],
        grand_total
      )
    )
    
    colnames(final_data) <- c(
      "Disease +",
      "Disease -",
      "Total"
    )
    
    rownames(final_data) <- c(
      "Test +",
      "Test -",
      "Total"
    )
    
    datatable(
      
      final_data,
      
      options = list(
        dom = "t",
        paging = FALSE,
        searching = FALSE,
        ordering = FALSE,
        info = FALSE,
        
        columnDefs = list(
          list(
            className = "dt-center",
            targets = "_all"
          )
        )
      ),
      
      rownames = TRUE
    )
    
  }, server = FALSE)
  
  output$history_table <- renderDT({
    
    hist <- history_data()
    
    if (nrow(hist) == 0) {
      
      return(
        datatable(
          data.frame(
            "No calculations yet" = "",
            check.names = FALSE
          ),
          
          options = list(
            dom = "t",
            paging = FALSE,
            ordering = FALSE,
            info = FALSE
          )
        )
      )
    }
    
    datatable(
      
      hist,
      
      options = list(
        pageLength = 10,
        lengthMenu = c(10, 25, 50),
        dom = "ltp",
        
        columnDefs = list(
          list(
            className = "dt-center",
            targets = "_all"
          )
        )
      ),
      
      rownames = FALSE
    )
    
  }, server = FALSE)
  
  observeEvent(input$clear_history, {
    
    showModal(
      
      modalDialog(
        
        title = "Clear History",
        
        "Are you sure you want to clear all calculation history?",
        
        footer = tagList(
          
          modalButton("Cancel"),
          
          actionButton(
            "confirm_clear",
            "Yes, Clear",
            class = "btn-danger"
          )
        )
      )
    )
  })
  
  observeEvent(input$confirm_clear, {
    
    history_data(
      empty_history()
    )
    
    removeModal()
    
    showNotification(
      "History cleared.",
      type = "message",
      duration = 3
    )
  })
  
  output$downloadData <- downloadHandler(
    
    filename = function() {
      
      paste0(
        "EBDT_result_",
        format(
          Sys.time(),
          "%Y%m%d_%H%M%S"
        ),
        ".txt"
      )
    },
    
    contentType = "text/plain",
    
    content = function(file) {
      
      result <- last_result()
      
      if (is.null(result)) {
        
        stop(
          "Please click Calculate before downloading results."
        )
      }
      
      p <- result$params
      
      c_value_text <- if (
        p$study &&
        !is.null(p$c_value)
      ) {
        
        paste(
          "Weighted Kappa c_value:",
          p$c_value
        )
        
      } else if (p$study) {
        
        "Weighted Kappa c_value: Not specified (default values)"
        
      } else {
        
        "Weighted Kappa: Not applicable"
      }
      
      header <- c(
        
        "EBDT - Binary Diagnostic Test Evaluation Report",
        
        "================================================",
        
        "",
        
        paste(
          "Date:",
          format(
            result$timestamp,
            "%Y-%m-%d %H:%M:%S"
          )
        ),
        
        paste(
          "Study Type:",
          p$study_label
        ),
        
        paste(
          "Parameters:",
          p$target
        ),
        
        "",
        
        paste("TP:", p$s1),
        paste("FP:", p$r1),
        paste("FN:", p$s0),
        paste("TN:", p$r0),
        
        "",
        
        paste(
          "Confidence level:",
          p$conflev
        ),
        
        paste(
          "Decimals:",
          p$digits
        ),
        
        c_value_text,
        
        "",
        
        "RESULTS",
        
        "=======",
        
        ""
      )
      
      writeLines(
        
        c(
          header,
          result$text
        ),
        
        con = file,
        
        useBytes = TRUE
      )
    }
  )
  
  plot_dir <- tempfile(
    "ebdt_plots_"
  )
  
  dir.create(
    plot_dir,
    recursive = TRUE
  )
  
  plot_resource_prefix <- paste0(
    
    "ebdt_",
    
    paste(
      sample(
        c(letters, 0:9),
        20,
        replace = TRUE
      ),
      collapse = ""
    )
  )
  
  shiny::addResourcePath(
    plot_resource_prefix,
    plot_dir
  )
  
  session$onSessionEnded(function() {
    
    shiny::removeResourcePath(
      plot_resource_prefix
    )
    
    unlink(
      plot_dir,
      recursive = TRUE,
      force = TRUE
    )
  })
  
  plot_paths <- eventReactive(
    input$generate_plots,
    {
      
      tryCatch({
        
        p <- get_parameters()
        
        is_cross <- p$study
        
        is_retrospective <- !is_cross
        
        forest_selected <- character()
        
        if (isTRUE(input$plot_forest)) {
          
          selected <- input$forest_panels
          
          if (is.null(selected)) {
            selected <- character()
          }
          
          if ("all" %in% selected) {
            
            forest_selected <- "all"
            
          } else {
            
            forest_selected <- selected[
              selected %in% c(
                "accuracy",
                "youden",
                "lr"
              )
            ]
          }
        }
        
        kappa_selected <- character()
        
        if (isTRUE(input$plot_kappa)) {
          
          selected <- input$kappa_panels
          
          if (is.null(selected)) {
            selected <- character()
          }
          
          kappa_selected <- selected[
            selected %in% c(
              "wald",
              "logit",
              "compare"
            )
          ]
        }
        
        messages <- character()
        
        if (is_retrospective) {
          
          if (isTRUE(input$plot_forest)) {
            
            messages <- c(
              messages,
              
              paste(
                "These are the charts that can be",
                "presented in a retrospective study."
              )
            )
          }
          
          if (isTRUE(input$plot_kappa)) {
            
            messages <- c(
              messages,
              
              paste(
                "Kappa coefficient cannot be calculated",
                "in a retrospective study."
              )
            )
          }
          
          forest_selected <- forest_selected[
            forest_selected %in% c(
              "accuracy",
              "lr",
              "all"
            )
          ]
          
          kappa_selected <- character()
        }

        specs <- c(
          
          lapply(
            forest_selected,
            
            function(panel) {
              
              list(
                type = "forest",
                panel = panel
              )
            }
          ),
          
          lapply(
            kappa_selected,
            
            function(panel) {
              
              list(
                type = "kappa",
                panel = panel
              )
            }
          )
        )
        
        if (!length(specs)) {
          
          if (!length(messages)) {
            
            showNotification(
              "Select at least one panel to generate charts.",
              type = "warning"
            )
          }
          
          return(
            list(
              paths = character(),
              labels = character(),
              messages = messages
            )
          )
        }
        
        fit <- ebdt(
          
          s1 = p$s1,
          r1 = p$r1,
          s0 = p$s0,
          r0 = p$r0,
          
          conflev = p$conflev,
          
          digits = p$digits,
          
          c_value = if (is_cross) {
            p$c_value
          } else {
            NULL
          },
          
          study = is_cross,
          
          verbose = FALSE,
          
          print_table = FALSE,
          
          quiet = TRUE
        )
        
        create_plot <- function(type, panel) {
          
          file <- tempfile(
            
            pattern = paste0(
              type,
              "_",
              panel,
              "_"
            ),
            
            tmpdir = plot_dir,
            
            fileext = ".png"
          )
          
          grDevices::png(
            
            filename = file,
            
            width = 1400,
            
            height = 900,
            
            res = 120
          )
          
          device <- grDevices::dev.cur()
          
          on.exit({
            
            if (
              device %in% grDevices::dev.list()
            ) {
              
              grDevices::dev.off(
                device
              )
            }
            
          }, add = TRUE)
          
          suppressMessages(
            
            ebdt_plot(
              
              fit,
              
              type = type,
              
              panel = panel,
              
              study = is_cross
            )
          )
          
          grDevices::dev.off(
            device
          )
          
          if (
            !file.exists(file) ||
            file.info(file)$size <= 0
          ) {
            
            unlink(file)
            
            stop(
              "The chart could not be created: ",
              type,
              " / ",
              panel
            )
          }
          
          file
        }
        
        paths <- vapply(
          
          specs,
          
          function(spec) {
            
            create_plot(
              spec$type,
              spec$panel
            )
          },
          
          character(1)
        )
        
        labels <- vapply(
          
          specs,
          
          function(spec) {
            
            switch(
              
              spec$panel,
              
              accuracy = "Accuracy",
              
              youden = "Youden",
              
              lr = "Likelihood Ratios",
              
              all = "All forest panels (joint plot)",
              
              wald = "Kappa - IC Wald",
              
              logit = "Kappa - IC Logit",
              
              compare = "Kappa - Compare (overlaid intervals)",
              
              spec$panel
            )
          },
          
          character(1)
        )
        
        list(
          
          paths = paths,
          
          labels = labels,
          
          messages = messages
        )
        
      }, error = function(e) {
        
        showNotification(
          
          paste(
            "Error generating the charts:",
            conditionMessage(e)
          ),
          
          type = "error",
          
          duration = 10
        )
        
        list(
          paths = character(),
          labels = character(),
          messages = character()
        )
      })
    }
  )
  
  output$plot_gallery <- renderUI({
    
    result <- plot_paths()
    
    if (is.null(result)) {
      
      return(
        tags$p(
          "Select the options and press Generate plots."
        )
      )
    }
    
    message_tags <- lapply(
      
      result$messages,
      
      function(msg) {
        
        tags$div(
          
          class = "alert alert-info",
          
          msg
        )
      }
    )
    
    if (!length(result$paths)) {
      
      return(
        
        tagList(
          
          message_tags,
          
          tags$p(
            "There are no charts to display."
          )
        )
      )
    }
    
    tagList(
      
      message_tags,
      
      lapply(
        
        seq_along(result$paths),
        
        function(i) {
          
          tags$div(
            
            style = "
              margin-bottom:30px;
              background:white;
              padding:15px;
              border-radius:8px;
              box-shadow:0px 2px 6px rgba(0,0,0,0.15);
            ",
            
            tags$h4(
              result$labels[i]
            ),
            
            tags$img(
              
              src = paste0(
                
                "/",
                
                plot_resource_prefix,
                
                "/",
                
                basename(
                  result$paths[i]
                )
              ),
              
              style = "width:100%;height:auto;"
            )
          )
        }
      )
    )
  })
}


shinyApp(ui, server)