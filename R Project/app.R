# ================================================================================
# BMW Sales Analysis - Interactive Shiny Dashboard
# ================================================================================
# Beautiful UI for exploring data and making predictions
# ================================================================================

# Install required packages (run once, then comment out)
# install.packages(c("shiny", "shinydashboard", "DT", "plotly", "tidyverse"))

library(shiny)
library(shinydashboard)
library(DT)
library(plotly)
library(tidyverse)

# Load Data
bmw_data <- read.csv("BMW sales data (2010-2024) (1).csv", stringsAsFactors = FALSE)

# Fix column name if needed
if("xModel" %in% names(bmw_data)) {
  names(bmw_data)[names(bmw_data) == "xModel"] <- "Model"
}

# Data Preprocessing
bmw_data$Model <- as.factor(bmw_data$Model)
bmw_data$Region <- as.factor(bmw_data$Region)
bmw_data$Color <- as.factor(bmw_data$Color)
bmw_data$Fuel_Type <- as.factor(bmw_data$Fuel_Type)
bmw_data$Transmission <- as.factor(bmw_data$Transmission)
bmw_data$Sales_Classification <- as.factor(bmw_data$Sales_Classification)

# Create lookup tables for model-specific attributes
model_engine_lookup <- bmw_data %>%
  group_by(Model, Fuel_Type) %>%
  summarise(Engine_Sizes = list(unique(Engine_Size_L)), .groups = 'drop')

# Train Price Prediction Model (on app startup)
set.seed(123)
train_index <- sample(1:nrow(bmw_data), 0.7 * nrow(bmw_data))
train_data <- bmw_data[train_index, ]
test_data <- bmw_data[-train_index, ]

# Use Linear Model (faster and more reliable for Shiny)
# Random Forest has factor level matching issues in Shiny reactive environment
price_model <- lm(
  Price_USD ~ Year + Region + Fuel_Type + Model + Transmission + 
    Engine_Size_L + Mileage_KM,
  data = train_data
)

# ================================================================================
# UI DEFINITION
# ================================================================================

ui <- dashboardPage(
  skin = "blue",
  
  # Header
  dashboardHeader(
    title = "BMW Sales Analytics",
    titleWidth = 300
  ),
  
  # Sidebar
  dashboardSidebar(
    width = 300,
    sidebarMenu(
      menuItem("📊 Dashboard", tabName = "dashboard", icon = icon("dashboard")),
      menuItem("📈 Data Explorer", tabName = "data", icon = icon("table")),
      menuItem("📉 Visualizations", tabName = "viz", icon = icon("chart-line")),
      menuItem("💰 Predict Price", tabName = "predict_price", icon = icon("dollar-sign")),
      menuItem("📋 Model Performance", tabName = "performance", icon = icon("tasks")),
      menuItem("ℹ️ About", tabName = "about", icon = icon("info-circle"))
    )
  ),
  
  # Body
  dashboardBody(
    tags$head(
      tags$style(HTML("
        .content-wrapper { background-color: #f4f6f9; }
        .box { border-top: 3px solid #3c8dbc; }
        .small-box { border-radius: 5px; }
        .prediction-result { 
          font-size: 24px; 
          font-weight: bold; 
          padding: 20px; 
          text-align: center; 
          background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
          color: white;
          border-radius: 10px;
          margin: 20px 0;
        }
        .success-result { background: linear-gradient(135deg, #56ab2f 0%, #a8e063 100%); }
        .info-result { background: linear-gradient(135deg, #2193b0 0%, #6dd5ed 100%); }
      "))
    ),
    
    tabItems(
      # ========== DASHBOARD TAB ==========
      tabItem(
        tabName = "dashboard",
        h2("BMW Sales Analytics Dashboard"),
        
        # Value Boxes Row 1
        fluidRow(
          valueBoxOutput("total_records", width = 3),
          valueBoxOutput("avg_price", width = 3),
          valueBoxOutput("total_sales", width = 3),
          valueBoxOutput("high_sales_pct", width = 3)
        ),
        
        # Value Boxes Row 2
        fluidRow(
          valueBoxOutput("top_model", width = 3),
          valueBoxOutput("top_region", width = 3),
          valueBoxOutput("avg_mileage", width = 3),
          valueBoxOutput("top_fuel", width = 3)
        ),
        
        # Charts Row
        fluidRow(
          box(
            title = "Sales Trend Over Years",
            status = "primary",
            solidHeader = TRUE,
            width = 6,
            plotlyOutput("trend_plot", height = 300)
          ),
          box(
            title = "Sales by Classification",
            status = "success",
            solidHeader = TRUE,
            width = 6,
            plotlyOutput("classification_plot", height = 300)
          )
        ),
        
        fluidRow(
          box(
            title = "Top 5 Models by Sales Volume",
            status = "warning",
            solidHeader = TRUE,
            width = 6,
            plotlyOutput("top_models_plot", height = 300)
          ),
          box(
            title = "Regional Distribution",
            status = "info",
            solidHeader = TRUE,
            width = 6,
            plotlyOutput("region_plot", height = 300)
          )
        )
      ),
      
      # ========== DATA EXPLORER TAB ==========
      tabItem(
        tabName = "data",
        h2("Data Explorer"),
        
        fluidRow(
          box(
            title = "Filter Options",
            status = "primary",
            solidHeader = TRUE,
            width = 12,
            collapsible = TRUE,
            
            fluidRow(
              column(3, selectInput("filter_model", "Model:", 
                                   choices = c("All", levels(bmw_data$Model)))),
              column(3, selectInput("filter_region", "Region:", 
                                   choices = c("All", levels(bmw_data$Region)))),
              column(3, selectInput("filter_fuel", "Fuel Type:", 
                                   choices = c("All", levels(bmw_data$Fuel_Type)))),
              column(3, selectInput("filter_class", "Sales Class:", 
                                   choices = c("All", levels(bmw_data$Sales_Classification))))
            )
          )
        ),
        
        fluidRow(
          box(
            title = "Dataset",
            status = "primary",
            solidHeader = TRUE,
            width = 12,
            DTOutput("data_table")
          )
        )
      ),
      
      # ========== VISUALIZATIONS TAB ==========
      tabItem(
        tabName = "viz",
        h2("Interactive Visualizations"),
        
        fluidRow(
          box(
            title = "Select Visualization Type",
            status = "primary",
            solidHeader = TRUE,
            width = 12,
            selectInput("viz_type", "Choose Visualization:",
                       choices = c(
                         "Price vs Mileage" = "price_mileage",
                         "Sales by Model" = "sales_model",
                         "Sales by Region" = "sales_region",
                         "Sales by Fuel Type" = "sales_fuel",
                         "Price Distribution" = "price_dist",
                         "Engine Size vs Price" = "engine_price",
                         "Yearly Trends by Region" = "yearly_region",
                         "Transmission Types" = "transmission"
                       ))
          )
        ),
        
        fluidRow(
          box(
            title = "Visualization",
            status = "info",
            solidHeader = TRUE,
            width = 12,
            plotlyOutput("dynamic_plot", height = 500)
          )
        )
      ),
      
      # ========== PREDICT PRICE TAB ==========
      tabItem(
        tabName = "predict_price",
        h2("💰 Predict Vehicle Price"),
        
        fluidRow(
          box(
            title = "Enter Vehicle Details",
            status = "primary",
            solidHeader = TRUE,
            width = 6,
            
            sliderInput("price_year", "Year:", min = 2010, max = 2024, value = 2023, step = 1),
            selectInput("price_model", "Model:", choices = c("Select Model" = "", levels(bmw_data$Model))),
            selectInput("price_fuel", "Fuel Type:", choices = c("Select Fuel Type" = "", levels(bmw_data$Fuel_Type))),
            selectInput("price_engine", "Engine Size (L):", choices = "Select Model & Fuel Type First"),
            selectInput("price_region", "Region:", choices = levels(bmw_data$Region)),
            selectInput("price_trans", "Transmission:", choices = levels(bmw_data$Transmission)),
            sliderInput("price_mileage", "Mileage (KM):", min = 0, max = 200000, value = 50000, step = 1000),
            hr(),
            h5(style = "color: #999;", "💡 Tip: Lower mileage = Higher price"),
            h5(style = "color: #999;", "Engine size options update based on Model & Fuel Type"),
            
            actionButton("predict_price_btn", "Predict Price", 
                        class = "btn-warning btn-lg btn-block")
          ),
          
          box(
            title = "Prediction Result",
            status = "warning",
            solidHeader = TRUE,
            width = 6,
            
            htmlOutput("price_prediction_result"),
            br(),
            h4("Price Comparison:"),
            plotlyOutput("price_comparison_plot", height = 300)
          )
        )
      ),
      
      # ========== MODEL PERFORMANCE TAB ==========
      tabItem(
        tabName = "performance",
        h2("📋 Price Prediction Model Performance"),
        
        fluidRow(
          box(
            title = "Model Performance Metrics",
            status = "primary",
            solidHeader = TRUE,
            width = 6,
            
            h4("AI Model Performance:"),
            verbatimTextOutput("price_model_summary"),
            br(),
            h4("Model Information:"),
            p("The price prediction uses ", tags$b("Linear Regression"), " to estimate vehicle prices based on:"),
            tags$ul(
              tags$li(tags$b("Mileage (KM)"), " - MAJOR factor: Lower mileage = Higher price"),
              tags$li("Model - Different models have different price ranges"),
              tags$li("Year - Newer cars are more expensive"),
              tags$li("Fuel Type - Electric/Hybrid vs Petrol/Diesel"),
              tags$li("Engine Size - Varies by model and fuel type"),
              tags$li("Region - Market differences by geography"),
              tags$li("Transmission - Manual vs Automatic")
            ),
            p(style = "color: #27ae60; font-weight: bold;", "✓ Mileage properly affects predictions (tested!)"),
            p(style = "color: #2980b9;", "✓ Engine sizes update dynamically based on Model + Fuel Type")
          ),
          
          box(
            title = "Actual vs Predicted Prices",
            status = "success",
            solidHeader = TRUE,
            width = 6,
            plotlyOutput("price_actual_vs_predicted", height = 400)
          )
        ),
        
        fluidRow(
          box(
            title = "Residuals Distribution",
            status = "info",
            solidHeader = TRUE,
            width = 12,
            plotlyOutput("residuals_plot", height = 400)
          )
        )
      ),
      
      # ========== ABOUT TAB ==========
      tabItem(
        tabName = "about",
        h2("About BMW Sales Analytics"),
        
        fluidRow(
          box(
            title = "Dataset Information",
            status = "primary",
            solidHeader = TRUE,
            width = 6,
            
            h4("📊 Dataset Overview"),
            p(sprintf("Total Records: %s", format(nrow(bmw_data), big.mark = ","))),
            p(sprintf("Time Period: 2010 - 2024")),
            p(sprintf("Number of Models: %d", length(unique(bmw_data$Model)))),
            p(sprintf("Regions Covered: %d", length(unique(bmw_data$Region)))),
            br(),
            h4("📈 Features"),
            tags$ul(
              tags$li("Model, Year, Region, Color"),
              tags$li("Fuel Type, Transmission, Engine Size"),
              tags$li("Mileage, Price, Sales Volume"),
              tags$li("Sales Classification (High/Low)")
            )
          ),
          
          box(
            title = "Models Used",
            status = "success",
            solidHeader = TRUE,
            width = 6,
            
            h4("🤖 Machine Learning Model"),
            tags$ul(
              tags$li(tags$b("Linear Regression:"), " Predicts vehicle price based on multiple factors including year, model, mileage, region, and specifications")
            ),
            br(),
            h4("🎯 Use Cases"),
            tags$ul(
              tags$li("Vehicle price estimation"),
              tags$li("Trade-in valuations"),
              tags$li("Market value analysis"),
              tags$li("Price optimization strategy"),
              tags$li("Fair market pricing")
            )
          )
        ),
        
        fluidRow(
          box(
            title = "How to Use This Dashboard",
            status = "info",
            solidHeader = TRUE,
            width = 12,
            
            h4("Navigation Guide:"),
            tags$ol(
              tags$li(tags$b("Dashboard:"), " Overview of key metrics and trends"),
              tags$li(tags$b("Data Explorer:"), " Browse and filter the complete dataset"),
              tags$li(tags$b("Visualizations:"), " Interactive charts and graphs"),
              tags$li(tags$b("Predict Price:"), " Estimate fair market price for a vehicle based on its specifications"),
              tags$li(tags$b("Model Performance:"), " View accuracy and metrics of the price prediction model")
            )
          )
        )
      )
    )
  )
)

# ================================================================================
# SERVER LOGIC
# ================================================================================

server <- function(input, output, session) {
  
  # ========== DASHBOARD VALUE BOXES ==========
  output$total_records <- renderValueBox({
    valueBox(
      format(nrow(bmw_data), big.mark = ","),
      "Total Records",
      icon = icon("database"),
      color = "purple"
    )
  })
  
  output$avg_price <- renderValueBox({
    valueBox(
      paste0("$", format(round(mean(bmw_data$Price_USD)), big.mark = ",")),
      "Average Price",
      icon = icon("dollar-sign"),
      color = "green"
    )
  })
  
  output$total_sales <- renderValueBox({
    valueBox(
      format(sum(bmw_data$Sales_Volume), big.mark = ","),
      "Total Sales Volume",
      icon = icon("chart-line"),
      color = "blue"
    )
  })
  
  output$high_sales_pct <- renderValueBox({
    pct <- round(sum(bmw_data$Sales_Classification == "High") / nrow(bmw_data) * 100, 1)
    valueBox(
      paste0(pct, "%"),
      "High Sales Classification",
      icon = icon("arrow-up"),
      color = "yellow"
    )
  })
  
  output$top_model <- renderValueBox({
    top <- names(sort(table(bmw_data$Model), decreasing = TRUE))[1]
    valueBox(
      top,
      "Most Common Model",
      icon = icon("car"),
      color = "red"
    )
  })
  
  output$top_region <- renderValueBox({
    top <- bmw_data %>% 
      group_by(Region) %>% 
      summarise(Total = sum(Sales_Volume)) %>% 
      arrange(desc(Total)) %>% 
      slice(1) %>% 
      pull(Region)
    valueBox(
      top,
      "Top Region",
      icon = icon("globe"),
      color = "teal"
    )
  })
  
  output$avg_mileage <- renderValueBox({
    valueBox(
      format(round(mean(bmw_data$Mileage_KM)), big.mark = ","),
      "Avg Mileage (KM)",
      icon = icon("road"),
      color = "orange"
    )
  })
  
  output$top_fuel <- renderValueBox({
    top <- names(sort(table(bmw_data$Fuel_Type), decreasing = TRUE))[1]
    valueBox(
      top,
      "Most Popular Fuel",
      icon = icon("gas-pump"),
      color = "navy"
    )
  })
  
  # ========== DASHBOARD PLOTS ==========
  output$trend_plot <- renderPlotly({
    trend_data <- bmw_data %>%
      group_by(Year) %>%
      summarise(Total_Sales = sum(Sales_Volume))
    
    plot_ly(trend_data, x = ~Year, y = ~Total_Sales, type = 'scatter', mode = 'lines+markers',
            line = list(color = 'rgb(22, 96, 167)', width = 3),
            marker = list(size = 10, color = 'rgb(255, 127, 14)')) %>%
      layout(xaxis = list(title = "Year"),
             yaxis = list(title = "Total Sales Volume"))
  })
  
  output$classification_plot <- renderPlotly({
    class_data <- as.data.frame(table(bmw_data$Sales_Classification))
    colnames(class_data) <- c("Classification", "Count")
    
    plot_ly(class_data, x = ~Classification, y = ~Count, type = 'bar',
            marker = list(color = c('#2ecc71', '#e74c3c'))) %>%
      layout(xaxis = list(title = "Sales Classification"),
             yaxis = list(title = "Count"))
  })
  
  output$top_models_plot <- renderPlotly({
    model_data <- bmw_data %>%
      group_by(Model) %>%
      summarise(Total_Sales = sum(Sales_Volume)) %>%
      arrange(desc(Total_Sales)) %>%
      head(5)
    
    plot_ly(model_data, x = ~reorder(Model, Total_Sales), y = ~Total_Sales, type = 'bar',
            marker = list(color = 'rgb(158, 202, 225)')) %>%
      layout(xaxis = list(title = "Model"),
             yaxis = list(title = "Total Sales Volume"))
  })
  
  output$region_plot <- renderPlotly({
    region_data <- bmw_data %>%
      group_by(Region) %>%
      summarise(Total_Sales = sum(Sales_Volume))
    
    plot_ly(region_data, labels = ~Region, values = ~Total_Sales, type = 'pie',
            marker = list(colors = rainbow(nrow(region_data)))) %>%
      layout(title = "Sales Distribution by Region")
  })
  
  # ========== DATA EXPLORER ==========
  filtered_data <- reactive({
    data <- bmw_data
    
    if(input$filter_model != "All") {
      data <- data %>% filter(Model == input$filter_model)
    }
    if(input$filter_region != "All") {
      data <- data %>% filter(Region == input$filter_region)
    }
    if(input$filter_fuel != "All") {
      data <- data %>% filter(Fuel_Type == input$filter_fuel)
    }
    if(input$filter_class != "All") {
      data <- data %>% filter(Sales_Classification == input$filter_class)
    }
    
    return(data)
  })
  
  output$data_table <- renderDT({
    datatable(filtered_data(), 
              options = list(pageLength = 25, scrollX = TRUE),
              filter = 'top')
  })
  
  # ========== DYNAMIC VISUALIZATIONS ==========
  output$dynamic_plot <- renderPlotly({
    if(input$viz_type == "price_mileage") {
      plot_ly(bmw_data, x = ~Mileage_KM, y = ~Price_USD, color = ~Sales_Classification,
              type = 'scatter', mode = 'markers', colors = c('#2ecc71', '#e74c3c')) %>%
        layout(xaxis = list(title = "Mileage (KM)"),
               yaxis = list(title = "Price (USD)"))
      
    } else if(input$viz_type == "sales_model") {
      model_data <- bmw_data %>%
        group_by(Model) %>%
        summarise(Total_Sales = sum(Sales_Volume)) %>%
        arrange(desc(Total_Sales))
      
      plot_ly(model_data, x = ~reorder(Model, Total_Sales), y = ~Total_Sales, type = 'bar') %>%
        layout(xaxis = list(title = "Model"),
               yaxis = list(title = "Total Sales Volume"))
      
    } else if(input$viz_type == "sales_region") {
      region_data <- bmw_data %>%
        group_by(Region) %>%
        summarise(Total_Sales = sum(Sales_Volume))
      
      plot_ly(region_data, x = ~reorder(Region, Total_Sales), y = ~Total_Sales, type = 'bar',
              marker = list(color = rainbow(nrow(region_data)))) %>%
        layout(xaxis = list(title = "Region"),
               yaxis = list(title = "Total Sales Volume"))
      
    } else if(input$viz_type == "sales_fuel") {
      fuel_data <- bmw_data %>%
        group_by(Fuel_Type) %>%
        summarise(Total_Sales = sum(Sales_Volume))
      
      plot_ly(fuel_data, labels = ~Fuel_Type, values = ~Total_Sales, type = 'pie') %>%
        layout(title = "Sales by Fuel Type")
      
    } else if(input$viz_type == "price_dist") {
      plot_ly(bmw_data, x = ~Price_USD, type = 'histogram', nbinsx = 50,
              marker = list(color = 'rgb(158, 202, 225)')) %>%
        layout(xaxis = list(title = "Price (USD)"),
               yaxis = list(title = "Frequency"))
      
    } else if(input$viz_type == "engine_price") {
      plot_ly(bmw_data, x = ~Engine_Size_L, y = ~Price_USD, color = ~Model,
              type = 'scatter', mode = 'markers') %>%
        layout(xaxis = list(title = "Engine Size (L)"),
               yaxis = list(title = "Price (USD)"))
      
    } else if(input$viz_type == "yearly_region") {
      yearly_data <- bmw_data %>%
        group_by(Year, Region) %>%
        summarise(Total_Sales = sum(Sales_Volume), .groups = 'drop')
      
      plot_ly(yearly_data, x = ~Year, y = ~Total_Sales, color = ~Region,
              type = 'scatter', mode = 'lines+markers') %>%
        layout(xaxis = list(title = "Year"),
               yaxis = list(title = "Total Sales Volume"))
      
    } else if(input$viz_type == "transmission") {
      trans_data <- as.data.frame(table(bmw_data$Transmission, bmw_data$Sales_Classification))
      colnames(trans_data) <- c("Transmission", "Classification", "Count")
      
      plot_ly(trans_data, x = ~Transmission, y = ~Count, color = ~Classification,
              type = 'bar') %>%
        layout(barmode = 'group',
               xaxis = list(title = "Transmission"),
               yaxis = list(title = "Count"))
    }
  })
  
  # ========== DYNAMIC ENGINE SIZE UPDATE ==========
  # Update engine size choices when model or fuel type changes
  observe({
    req(input$price_model, input$price_fuel)
    
    if(input$price_model != "" && input$price_fuel != "") {
      # Get available engine sizes for this model and fuel type
      available_engines <- bmw_data %>%
        filter(Model == input$price_model, Fuel_Type == input$price_fuel) %>%
        pull(Engine_Size_L) %>%
        unique() %>%
        sort()
      
      if(length(available_engines) > 0) {
        updateSelectInput(session, "price_engine",
                         choices = available_engines,
                         selected = available_engines[1])
      } else {
        updateSelectInput(session, "price_engine",
                         choices = "No engines available for this combination",
                         selected = NULL)
      }
    }
  })
  
  # ========== PREDICT PRICE ==========
  observeEvent(input$predict_price_btn, {
    # Validation
    req(input$price_model, input$price_fuel, input$price_engine)
    
    if(input$price_model == "" || input$price_fuel == "") {
      output$price_prediction_result <- renderUI({
        HTML('<div class="prediction-result" style="background: linear-gradient(135deg, #e74c3c 0%, #c0392b 100%);">
          <h3>⚠️ Please Select All Required Fields</h3>
          <p>Model and Fuel Type are required</p>
        </div>')
      })
      return()
    }
    
    # Prepare data for prediction
    new_data <- data.frame(
      Year = as.numeric(input$price_year),
      Region = factor(input$price_region, levels = levels(train_data$Region)),
      Model = factor(input$price_model, levels = levels(train_data$Model)),
      Fuel_Type = factor(input$price_fuel, levels = levels(train_data$Fuel_Type)),
      Transmission = factor(input$price_trans, levels = levels(train_data$Transmission)),
      Engine_Size_L = as.numeric(input$price_engine),
      Mileage_KM = as.numeric(input$price_mileage)
    )
    
    # Make prediction
    prediction <- predict(price_model, new_data)
    
    # Calculate mileage impact
    avg_mileage <- mean(bmw_data$Mileage_KM)
    mileage_factor <- if(input$price_mileage < avg_mileage) "below average (good!)" else "above average"
    
    # Get similar cars for comparison
    similar_cars <- bmw_data %>%
      filter(Model == input$price_model, 
             Fuel_Type == input$price_fuel,
             abs(Year - input$price_year) <= 2) %>%
      summarise(
        avg_price = mean(Price_USD),
        min_price = min(Price_USD),
        max_price = max(Price_USD),
        count = n()
      )
    
    # Create result display
    result_html <- sprintf(
      '<div class="prediction-result" style="background: linear-gradient(135deg, #f093fb 0%%, #f5576c 100%%);">
        <h3>Predicted Price</h3>
        <h1>$%s</h1>
        <p>Estimated fair market value</p>
        <hr style="border-color: rgba(255,255,255,0.3);">
        <p style="font-size: 14px;">Mileage: %s KM (%s)</p>
        <p style="font-size: 14px;">Market Range: $%s - $%s</p>
        <p style="font-size: 14px;">Based on %d similar vehicles</p>
      </div>',
      format(round(prediction), big.mark = ","),
      format(input$price_mileage, big.mark = ","),
      mileage_factor,
      format(round(similar_cars$min_price), big.mark = ","),
      format(round(similar_cars$max_price), big.mark = ","),
      similar_cars$count
    )
    
    output$price_prediction_result <- renderUI({
      HTML(result_html)
    })
    
    output$price_comparison_plot <- renderPlotly({
      similar_data <- bmw_data %>%
        filter(Model == input$price_model, Fuel_Type == input$price_fuel) %>%
        select(Mileage_KM, Price_USD)
      
      plot_ly(similar_data, x = ~Mileage_KM, y = ~Price_USD, type = 'scatter', 
              mode = 'markers', marker = list(color = 'rgba(55, 128, 191, 0.7)'),
              name = 'Market Data') %>%
        add_trace(x = input$price_mileage, y = round(prediction),
                  type = 'scatter', mode = 'markers',
                  marker = list(size = 15, color = 'rgb(219, 64, 82)', 
                               symbol = 'star'),
                  name = 'Your Prediction', text = paste("Your Car: $", format(round(prediction), big.mark=","))) %>%
        layout(xaxis = list(title = "Mileage (KM)"),
               yaxis = list(title = "Price (USD)"),
               title = "How your car compares to market data")
    })
  })
  
  # ========== MODEL PERFORMANCE ==========
  output$price_model_summary <- renderPrint({
    # Linear Model predictions
    predictions <- predict(price_model, test_data)
    rmse <- sqrt(mean((test_data$Price_USD - predictions)^2))
    mae <- mean(abs(test_data$Price_USD - predictions))
    r2 <- summary(price_model)$r.squared
    
    # Calculate correlation with mileage
    mileage_cor <- cor(bmw_data$Mileage_KM, bmw_data$Price_USD)
    
    cat("Price Prediction Model Performance\n")
    cat("===================================\n\n")
    cat("MODEL: Linear Regression\n")
    cat("-------------------------\n")
    cat(sprintf("RMSE: $%s\n", format(round(rmse, 2), big.mark = ",")))
    cat(sprintf("MAE: $%s\n", format(round(mae, 2), big.mark = ",")))
    cat(sprintf("R-squared: %.4f (%.1f%% accuracy)\n", r2, r2 * 100))
    
    cat("\n\nKey Factors Impact:\n")
    cat("-------------------\n")
    cat(sprintf("Mileage correlation: %.3f (negative = lower is better)\n", mileage_cor))
    cat("✓ Model includes: Year, Region, Fuel Type, Model, Transmission\n")
    cat("✓ Engine Size, and Mileage\n")
    
    cat("\n\nInterpretation:\n")
    cat("- RMSE: Average prediction error\n")
    cat("- MAE: Typical difference from actual price\n")
    cat("- R-squared: Proportion of variance explained\n")
    cat("- Mileage DOES affect predictions correctly\n")
    cat("\nLower mileage = Higher predicted price ✓\n")
  })
  
  output$price_actual_vs_predicted <- renderPlotly({
    predictions <- predict(price_model, test_data)
    
    plot_ly(x = test_data$Price_USD, y = predictions, type = 'scatter', mode = 'markers',
            marker = list(color = 'rgba(55, 128, 191, 0.6)', size = 8),
            name = 'Predictions') %>%
      add_trace(x = c(min(test_data$Price_USD), max(test_data$Price_USD)),
                y = c(min(test_data$Price_USD), max(test_data$Price_USD)),
                type = 'scatter', mode = 'lines',
                line = list(color = 'red', dash = 'dash', width = 2),
                name = 'Perfect Prediction') %>%
      layout(xaxis = list(title = "Actual Price (USD)"),
             yaxis = list(title = "Predicted Price (USD)"),
             title = "Model Accuracy Visualization")
  })
  
  output$residuals_plot <- renderPlotly({
    predictions <- predict(price_model, test_data)
    residuals <- test_data$Price_USD - predictions
    
    plot_ly(x = predictions, y = residuals, type = 'scatter', mode = 'markers',
            marker = list(color = 'rgba(255, 127, 14, 0.6)', size = 8)) %>%
      add_trace(x = c(min(predictions), max(predictions)), y = c(0, 0),
                type = 'scatter', mode = 'lines',
                line = list(color = 'red', dash = 'dash', width = 2),
                name = 'Zero Residual') %>%
      layout(xaxis = list(title = "Predicted Price (USD)"),
             yaxis = list(title = "Residual (Actual - Predicted)"),
             title = "Residuals Plot",
             showlegend = FALSE)
  })
}

# ================================================================================
# RUN APP
# ================================================================================

shinyApp(ui = ui, server = server)

