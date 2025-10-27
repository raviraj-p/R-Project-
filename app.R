# Car Prices Analysis - Shiny Dashboard
# ======================================

library(shiny)
library(shinydashboard)
library(tidyverse)
library(plotly)
library(DT)
library(scales)
library(randomForest)

# Load pre-computed analysis results
if (!file.exists("analysis_results.RData")) {
  stop("Please run analysis.R first to generate the required data!")
}

load("analysis_results.RData")

# ========================================
# UI DEFINITION
# ========================================

ui <- dashboardPage(
  skin = "blue",
  
  # Dashboard Header
  dashboardHeader(
    title = "Car Prices Analytics",
    titleWidth = 280
  ),
  
  # Sidebar Menu
  dashboardSidebar(
    width = 280,
    sidebarMenu(
      id = "tabs",
      menuItem("📊 Dashboard", tabName = "dashboard", icon = icon("dashboard")),
      menuItem("📈 Market Analysis", tabName = "analysis", icon = icon("chart-line")),
      menuItem("🤖 Price Predictor", tabName = "predictor", icon = icon("calculator")),
      menuItem("📋 Data Explorer", tabName = "explorer", icon = icon("table")),
      menuItem("ℹ️ About", tabName = "about", icon = icon("info-circle"))
    )
  ),
  
  # Dashboard Body
  dashboardBody(
    # Custom CSS for better styling
    tags$head(
      tags$style(HTML("
        .content-wrapper { background-color: #f4f6f9; }
        .box { border-radius: 5px; box-shadow: 0 1px 3px rgba(0,0,0,0.12); }
        .small-box { border-radius: 5px; }
        .value-box-custom { font-size: 24px; font-weight: bold; }
        .btn-predict { 
          background-color: #3c8dbc; 
          color: white; 
          font-size: 16px;
          padding: 10px 30px;
          border-radius: 5px;
        }
        .btn-predict:hover { background-color: #357ca5; }
      "))
    ),
    
    tabItems(
      # ========================================
      # TAB 1: DASHBOARD
      # ========================================
      tabItem(
        tabName = "dashboard",
        
        h2("Car Sales Dashboard", style = "font-weight: 600; color: #3c8dbc;"),
        p("Overview of car sales and pricing trends", style = "color: #666; margin-bottom: 20px;"),
        
        # Value Boxes
        fluidRow(
          valueBoxOutput("total_sales_box", width = 3),
          valueBoxOutput("avg_price_box", width = 3),
          valueBoxOutput("median_price_box", width = 3),
          valueBoxOutput("avg_odometer_box", width = 3)
        ),
        
        # Charts Row 1
        fluidRow(
          box(
            title = "Price Distribution",
            status = "primary",
            solidHeader = TRUE,
            width = 6,
            plotlyOutput("price_distribution_plot", height = 300)
          ),
          box(
            title = "Top 10 Car Manufacturers by Volume",
            status = "primary",
            solidHeader = TRUE,
            width = 6,
            plotlyOutput("top_makes_plot", height = 300)
          )
        ),
        
        # Charts Row 2
        fluidRow(
          box(
            title = "Average Price by Body Type",
            status = "info",
            solidHeader = TRUE,
            width = 6,
            plotlyOutput("price_by_body_plot", height = 300)
          ),
          box(
            title = "Price vs Odometer Reading",
            status = "info",
            solidHeader = TRUE,
            width = 6,
            plotlyOutput("price_vs_odometer_plot", height = 300)
          )
        )
      ),
      
      # ========================================
      # TAB 2: MARKET ANALYSIS
      # ========================================
      tabItem(
        tabName = "analysis",
        
        h2("Market Analysis", style = "font-weight: 600; color: #3c8dbc;"),
        p("Detailed market trends and insights", style = "color: #666; margin-bottom: 20px;"),
        
        fluidRow(
          box(
            title = "Top 15 Brands by Average Price",
            status = "success",
            solidHeader = TRUE,
            width = 12,
            plotlyOutput("avg_price_by_make_plot", height = 400)
          )
        ),
        
        fluidRow(
          box(
            title = "Price Category Distribution",
            status = "warning",
            solidHeader = TRUE,
            width = 6,
            plotlyOutput("price_category_plot", height = 350)
          ),
          box(
            title = "Model Performance Metrics",
            status = "success",
            solidHeader = TRUE,
            width = 6,
            htmlOutput("model_metrics")
          )
        ),
        
        fluidRow(
          box(
            title = "Feature Importance (Top 10)",
            status = "primary",
            solidHeader = TRUE,
            width = 12,
            plotlyOutput("feature_importance_plot", height = 400)
          )
        )
      ),
      
      # ========================================
      # TAB 3: PRICE PREDICTOR
      # ========================================
      tabItem(
        tabName = "predictor",
        
        h2("Car Price Predictor", style = "font-weight: 600; color: #3c8dbc;"),
        p("Use our machine learning model to predict car prices", style = "color: #666; margin-bottom: 20px;"),
        
        fluidRow(
          box(
            title = "Enter Car Details",
            status = "primary",
            solidHeader = TRUE,
            width = 6,
            
            selectInput("pred_make", "Make", 
                       choices = NULL,
                       selected = NULL),
            
            numericInput("pred_year", "Year", 
                        value = 2015, 
                        min = 2000, 
                        max = 2025),
            
            selectInput("pred_body", "Body Type",
                       choices = NULL,
                       selected = NULL),
            
            selectInput("pred_transmission", "Transmission",
                       choices = c("automatic", "manual"),
                       selected = "automatic"),
            
            numericInput("pred_odometer", "Odometer (miles)",
                        value = 15000,
                        min = 0,
                        max = 300000),
            
            sliderInput("pred_condition", "Condition (1-50)",
                       value = 35,
                       min = 1,
                       max = 50),
            
            selectInput("pred_state", "State",
                       choices = NULL,
                       selected = NULL),
            
            numericInput("pred_mmr", "MMR Value",
                        value = 20000,
                        min = 1000,
                        max = 200000),
            
            br(),
            actionButton("predict_btn", "Predict Price", 
                        class = "btn-predict btn-block")
          ),
          
          box(
            title = "Prediction Results",
            status = "success",
            solidHeader = TRUE,
            width = 6,
            
            uiOutput("prediction_output"),
            
            br(),
            br(),
            
            plotlyOutput("prediction_comparison_plot", height = 300)
          )
        )
      ),
      
      # ========================================
      # TAB 4: DATA EXPLORER
      # ========================================
      tabItem(
        tabName = "explorer",
        
        h2("Data Explorer", style = "font-weight: 600; color: #3c8dbc;"),
        p("Browse and filter the car sales dataset", style = "color: #666; margin-bottom: 20px;"),
        
        fluidRow(
          box(
            title = "Filters",
            status = "primary",
            solidHeader = TRUE,
            width = 12,
            collapsible = TRUE,
            
            fluidRow(
              column(3,
                    selectInput("filter_make", "Make", 
                              choices = c("All", setNames(
                                sort(unique(app_data_sample$make)),
                                str_to_title(sort(unique(app_data_sample$make)))
                              )),
                              selected = "All")
              ),
              column(3,
                    selectInput("filter_body", "Body Type",
                              choices = c("All", setNames(
                                sort(unique(app_data_sample$body)),
                                str_to_title(sort(unique(app_data_sample$body)))
                              )),
                              selected = "All")
              ),
              column(3,
                    sliderInput("filter_year", "Year Range",
                              min = min(app_data_sample$year, na.rm = TRUE),
                              max = max(app_data_sample$year, na.rm = TRUE),
                              value = c(min(app_data_sample$year, na.rm = TRUE),
                                      max(app_data_sample$year, na.rm = TRUE)),
                              sep = "")
              ),
              column(3,
                    sliderInput("filter_price", "Price Range",
                              min = 0,
                              max = 100000,
                              value = c(0, 100000),
                              pre = "$")
              )
            )
          )
        ),
        
        fluidRow(
          box(
            title = "Car Sales Data",
            status = "info",
            solidHeader = TRUE,
            width = 12,
            
            DTOutput("data_table")
          )
        )
      ),
      
      # ========================================
      # TAB 5: ABOUT
      # ========================================
      tabItem(
        tabName = "about",
        
        h2("About This Dashboard", style = "font-weight: 600; color: #3c8dbc;"),
        
        fluidRow(
          box(
            width = 12,
            
            h3("Project Overview"),
            p("This interactive dashboard provides comprehensive analysis and prediction capabilities 
              for car pricing data. It combines exploratory data analysis, machine learning, and 
              interactive visualizations to help understand the car market."),
            
            h3("Features"),
            tags$ul(
              tags$li(tags$b("Dashboard:"), " Overview of key metrics and trends"),
              tags$li(tags$b("Market Analysis:"), " Detailed insights into pricing patterns by manufacturer, body type, and more"),
              tags$li(tags$b("Price Predictor:"), " Machine learning-powered price prediction tool"),
              tags$li(tags$b("Data Explorer:"), " Interactive table to browse and filter the dataset")
            ),
            
            h3("Machine Learning Model"),
            p("The price prediction model uses a Random Forest algorithm trained on historical car sales data. 
              The model considers factors including:"),
            tags$ul(
              tags$li("Car make and model year"),
              tags$li("Body type and transmission"),
              tags$li("Odometer reading and condition"),
              tags$li("MMR (Manheim Market Report) value"),
              tags$li("Geographic location (state)")
            ),
            
            h3("Data Source"),
            p("The dataset contains car sales records including selling prices, vehicle specifications,
              condition ratings, and sale dates."),
            
            h3("Technology Stack"),
            tags$ul(
              tags$li(tags$b("R:"), " Statistical computing and analysis"),
              tags$li(tags$b("Shiny:"), " Interactive web application framework"),
              tags$li(tags$b("tidyverse:"), " Data manipulation and visualization"),
              tags$li(tags$b("randomForest:"), " Machine learning model"),
              tags$li(tags$b("plotly:"), " Interactive charts")
            ),
            
            hr(),
            
            p(em("Created with ❤️ using R and Shiny"), style = "text-align: center; color: #666;")
          )
        )
      )
    )
  )
)

# ========================================
# SERVER LOGIC
# ========================================

server <- function(input, output, session) {
  
  # Update predictor choices with actual data
  # Display in Title Case for better UI, but keep values lowercase
  observe({
    makes_sorted <- sort(unique(as.character(app_data_sample$make)))
    bodies_sorted <- sort(unique(as.character(app_data_sample$body)))
    states_sorted <- sort(unique(as.character(app_data_sample$state)))
    
    updateSelectInput(session, "pred_make", 
                     choices = setNames(makes_sorted, str_to_title(makes_sorted)))
    updateSelectInput(session, "pred_body",
                     choices = setNames(bodies_sorted, str_to_title(bodies_sorted)))
    updateSelectInput(session, "pred_state",
                     choices = setNames(states_sorted, toupper(states_sorted)))
  })
  
  # ========================================
  # DASHBOARD TAB OUTPUTS
  # ========================================
  
  # Value Boxes
  output$total_sales_box <- renderValueBox({
    valueBox(
      format(summary_stats$total_sales, big.mark = ","),
      "Total Sales",
      icon = icon("car"),
      color = "blue"
    )
  })
  
  output$avg_price_box <- renderValueBox({
    valueBox(
      dollar(round(summary_stats$mean_price, 0)),
      "Average Price",
      icon = icon("dollar-sign"),
      color = "green"
    )
  })
  
  output$median_price_box <- renderValueBox({
    valueBox(
      dollar(round(summary_stats$median_price, 0)),
      "Median Price",
      icon = icon("chart-line"),
      color = "yellow"
    )
  })
  
  output$avg_odometer_box <- renderValueBox({
    valueBox(
      format(round(summary_stats$mean_odometer, 0), big.mark = ","),
      "Avg. Mileage",
      icon = icon("road"),
      color = "red"
    )
  })
  
  # Price Distribution
  output$price_distribution_plot <- renderPlotly({
    p <- app_data_sample %>%
      ggplot(aes(x = sellingprice)) +
      geom_histogram(bins = 50, fill = "#3c8dbc", alpha = 0.7) +
      scale_x_continuous(labels = dollar_format()) +
      labs(x = "Selling Price", y = "Count") +
      theme_minimal()
    
    ggplotly(p, tooltip = c("x", "y"))
  })
  
  # Top Makes
  output$top_makes_plot <- renderPlotly({
    p <- top_makes %>%
      head(10) %>%
      ggplot(aes(x = reorder(make, n), y = n, fill = make)) +
      geom_col(show.legend = FALSE) +
      coord_flip() +
      labs(x = "", y = "Number of Sales") +
      theme_minimal() +
      scale_fill_viridis_d()
    
    ggplotly(p, tooltip = c("x", "y"))
  })
  
  # Price by Body Type
  output$price_by_body_plot <- renderPlotly({
    p <- price_by_body %>%
      ggplot(aes(x = reorder(body, avg_price), y = avg_price, fill = body)) +
      geom_col(show.legend = FALSE) +
      coord_flip() +
      scale_y_continuous(labels = dollar_format()) +
      labs(x = "", y = "Average Price") +
      theme_minimal() +
      scale_fill_brewer(palette = "Set3")
    
    ggplotly(p, tooltip = c("x", "y"))
  })
  
  # Price vs Odometer
  output$price_vs_odometer_plot <- renderPlotly({
    sample_data <- app_data_sample %>%
      sample_n(min(5000, nrow(app_data_sample)))
    
    p <- sample_data %>%
      ggplot(aes(x = odometer, y = sellingprice)) +
      geom_point(alpha = 0.3, color = "#3c8dbc") +
      geom_smooth(method = "lm", color = "red", se = FALSE) +
      scale_x_continuous(labels = comma_format()) +
      scale_y_continuous(labels = dollar_format()) +
      labs(x = "Odometer (miles)", y = "Selling Price") +
      theme_minimal()
    
    ggplotly(p, tooltip = c("x", "y"))
  })
  
  # ========================================
  # ANALYSIS TAB OUTPUTS
  # ========================================
  
  # Average Price by Make
  output$avg_price_by_make_plot <- renderPlotly({
    p <- avg_price_by_make %>%
      ggplot(aes(x = reorder(make, avg_price), y = avg_price, fill = make)) +
      geom_col(show.legend = FALSE) +
      coord_flip() +
      scale_y_continuous(labels = dollar_format()) +
      labs(x = "", y = "Average Selling Price", 
           title = "Premium brands command higher prices") +
      theme_minimal() +
      scale_fill_viridis_d()
    
    ggplotly(p, tooltip = c("x", "y"))
  })
  
  # Price Category Distribution
  output$price_category_plot <- renderPlotly({
    category_data <- app_data_sample %>%
      count(price_category) %>%
      mutate(pct = n / sum(n) * 100)
    
    plot_ly(category_data, 
            labels = ~price_category, 
            values = ~n,
            type = 'pie',
            textposition = 'inside',
            textinfo = 'label+percent',
            marker = list(colors = c('#00c0ef', '#3c8dbc', '#dd4b39', '#f39c12'))) %>%
      layout(showlegend = TRUE)
  })
  
  # Model Metrics
  output$model_metrics <- renderUI({
    HTML(paste0(
      "<div style='padding: 20px;'>",
      "<h4 style='color: #3c8dbc; margin-top: 0;'>Random Forest Model Performance</h4>",
      "<div style='margin: 20px 0;'>",
      "<div style='background: #f4f6f9; padding: 15px; border-radius: 5px; margin-bottom: 10px;'>",
      "<strong>R-squared:</strong> ", sprintf("%.4f", r_squared),
      "<p style='color: #666; font-size: 12px; margin: 5px 0 0 0;'>Explains ", 
      sprintf("%.1f%%", r_squared * 100), " of price variance</p>",
      "</div>",
      "<div style='background: #f4f6f9; padding: 15px; border-radius: 5px; margin-bottom: 10px;'>",
      "<strong>RMSE:</strong> $", format(round(rmse, 0), big.mark = ","),
      "<p style='color: #666; font-size: 12px; margin: 5px 0 0 0;'>Root Mean Square Error</p>",
      "</div>",
      "<div style='background: #f4f6f9; padding: 15px; border-radius: 5px; margin-bottom: 10px;'>",
      "<strong>MAE:</strong> $", format(round(mae, 0), big.mark = ","),
      "<p style='color: #666; font-size: 12px; margin: 5px 0 0 0;'>Mean Absolute Error</p>",
      "</div>",
      "<div style='background: #f4f6f9; padding: 15px; border-radius: 5px;'>",
      "<strong>MAPE:</strong> ", sprintf("%.2f%%", mape),
      "<p style='color: #666; font-size: 12px; margin: 5px 0 0 0;'>Mean Absolute Percentage Error</p>",
      "</div>",
      "</div>",
      "</div>"
    ))
  })
  
  # Feature Importance
  output$feature_importance_plot <- renderPlotly({
    p <- var_importance_df %>%
      head(10) %>%
      ggplot(aes(x = reorder(Variable, Importance), y = Importance, fill = Variable)) +
      geom_col(show.legend = FALSE) +
      coord_flip() +
      labs(x = "", y = "Importance Score",
           title = "Features ranked by predictive power") +
      theme_minimal() +
      scale_fill_viridis_d()
    
    ggplotly(p, tooltip = c("x", "y"))
  })
  
  # ========================================
  # PREDICTOR TAB OUTPUTS
  # ========================================
  
  # Price Prediction
  predicted_price <- eventReactive(input$predict_btn, {
    
    # Calculate car age
    car_age_val <- 2024 - input$pred_year
    
    # Handle categorical variables - map to "Other" if not in training data
    make_val <- if (input$pred_make %in% levels(rf_model$forest$xlevels$make)) {
      input$pred_make
    } else {
      "Other"
    }
    
    body_val <- if (input$pred_body %in% levels(rf_model$forest$xlevels$body)) {
      input$pred_body
    } else {
      levels(rf_model$forest$xlevels$body)[1]  # Use first body type as fallback
    }
    
    state_val <- if (input$pred_state %in% levels(rf_model$forest$xlevels$state)) {
      input$pred_state
    } else {
      "Other"
    }
    
    # Create input data frame
    new_data <- data.frame(
      year = input$pred_year,
      odometer = input$pred_odometer,
      condition = input$pred_condition,
      car_age = car_age_val,
      mmr = input$pred_mmr,
      make = factor(make_val, levels = levels(rf_model$forest$xlevels$make)),
      body = factor(body_val, levels = levels(rf_model$forest$xlevels$body)),
      transmission = factor(input$pred_transmission, levels = levels(rf_model$forest$xlevels$transmission)),
      state = factor(state_val, levels = levels(rf_model$forest$xlevels$state))
    )
    
    # Make prediction
    log_pred <- predict(rf_model, new_data)
    price_pred <- exp(log_pred) - 1
    
    # Calculate confidence interval (rough estimate)
    lower <- price_pred * 0.85
    upper <- price_pred * 1.15
    
    list(
      predicted = price_pred,
      lower = lower,
      upper = upper,
      mmr = input$pred_mmr
    )
  })
  
  output$prediction_output <- renderUI({
    pred <- predicted_price()
    
    HTML(paste0(
      "<div style='text-align: center; padding: 30px 20px;'>",
      "<h3 style='color: #3c8dbc; margin: 0;'>Predicted Selling Price</h3>",
      "<div style='font-size: 48px; font-weight: bold; color: #00c0ef; margin: 20px 0;'>",
      dollar(round(pred$predicted, 0)),
      "</div>",
      "<div style='background: #f4f6f9; padding: 15px; border-radius: 5px; margin: 20px 0;'>",
      "<p style='margin: 5px 0; color: #666;'><strong>Confidence Range:</strong></p>",
      "<p style='margin: 5px 0; font-size: 18px;'>",
      dollar(round(pred$lower, 0)), " - ", dollar(round(pred$upper, 0)),
      "</p>",
      "</div>",
      "<div style='background: #f4f6f9; padding: 15px; border-radius: 5px;'>",
      "<p style='margin: 5px 0; color: #666;'><strong>vs. MMR Value:</strong></p>",
      "<p style='margin: 5px 0; font-size: 18px;'>",
      dollar(pred$mmr),
      " <span style='color: ", 
      ifelse(pred$predicted > pred$mmr, "#00a65a", "#dd4b39"), ";'>(",
      ifelse(pred$predicted > pred$mmr, "+", ""),
      dollar(round(pred$predicted - pred$mmr, 0)), ")</span>",
      "</p>",
      "</div>",
      "</div>"
    ))
  })
  
  output$prediction_comparison_plot <- renderPlotly({
    pred <- predicted_price()
    
    comparison_data <- data.frame(
      Category = c("MMR Value", "Predicted Price"),
      Value = c(pred$mmr, pred$predicted)
    )
    
    plot_ly(comparison_data, x = ~Category, y = ~Value, type = 'bar',
            marker = list(color = c('#3c8dbc', '#00c0ef'))) %>%
      layout(
        yaxis = list(title = "Price ($)"),
        xaxis = list(title = ""),
        showlegend = FALSE
      )
  })
  
  # ========================================
  # DATA EXPLORER TAB OUTPUTS
  # ========================================
  
  # Filtered Data
  filtered_data <- reactive({
    data <- app_data_sample
    
    if (input$filter_make != "All") {
      data <- data %>% filter(make == input$filter_make)
    }
    
    if (input$filter_body != "All") {
      data <- data %>% filter(body == input$filter_body)
    }
    
    data <- data %>%
      filter(year >= input$filter_year[1],
             year <= input$filter_year[2],
             sellingprice >= input$filter_price[1],
             sellingprice <= input$filter_price[2])
    
    data %>%
      select(year, make, model, body, transmission, odometer, 
             condition, sellingprice, mmr, state) %>%
      arrange(desc(sellingprice))
  })
  
  output$data_table <- renderDT({
    datatable(
      filtered_data(),
      options = list(
        pageLength = 25,
        scrollX = TRUE,
        searchHighlight = TRUE,
        autoWidth = TRUE
      ),
      rownames = FALSE,
      filter = 'top'
    ) %>%
      formatCurrency(columns = c("sellingprice", "mmr"), currency = "$", digits = 0) %>%
      formatRound(columns = c("odometer"), digits = 0)
  })
}

# ========================================
# RUN APP
# ========================================

shinyApp(ui, server)

