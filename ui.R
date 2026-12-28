graphique <- function(id, titre, largeur = 6, hauteur = 380) {
  box(title = titre, width = largeur, plotlyOutput(id, height = hauteur))
}

dashboardPage(
  skin = "green",
  dashboardHeader(title = "Énergie mondiale"),

  dashboardSidebar(
    sidebarMenu(
      menuItem("Vue d'ensemble", tabName = "ensemble", icon = icon("gauge")),
      menuItem("Sources d'énergie", tabName = "sources", icon = icon("bolt")),
      menuItem("Régions du monde", tabName = "regions", icon = icon("earth-africa")),
      menuItem("Renouvelables", tabName = "renouvelables", icon = icon("leaf")),
      menuItem("Données", tabName = "donnees", icon = icon("table"))
    ),
    hr(),
    sliderInput("annee", "Année", min = premiere_annee, max = derniere_annee,
                value = derniere_annee, step = 1, sep = ""),
    checkboxGroupInput("regions", "Régions", choices = liste_regions, selected = liste_regions)
  ),

  dashboardBody(
    tags$head(tags$style(HTML("
      .skin-green .main-header .navbar, .skin-green .main-header .logo,
      .skin-green .main-header .logo:hover { background-color: #2F6B4F; }
      .small-box.bg-black { background-color: #3F4448 !important; }
      .small-box.bg-red { background-color: #6B4A3A !important; }
      .small-box.bg-green { background-color: #2F6B4F !important; }
      .small-box.bg-orange { background-color: #B5652B !important; }
      .small-box { min-height: 118px; }
    "))),
    tabItems(
      tabItem("ensemble",
        fluidRow(
          valueBoxOutput("carte_conso", width = 3),
          valueBoxOutput("carte_fossiles", width = 3),
          valueBoxOutput("carte_renouvelables", width = 3),
          valueBoxOutput("carte_region", width = 3)
        ),
        fluidRow(
          graphique("mix_circulaire", "Mix énergétique mondial"),
          graphique("mix_barres", "Consommation mondiale par source")
        )
      ),
      tabItem("sources",
        fluidRow(
          graphique("evolution_sources", "Consommation mondiale par source"),
          graphique("top_pays", "Dix premiers pays consommateurs")
        ),
        fluidRow(graphique("mix_regions", "Mix énergétique par région", 12))
      ),
      tabItem("regions",
        fluidRow(
          graphique("croissance", "Croissance de la consommation"),
          graphique("boites", "Énergie par habitant selon les pays")
        ),
        fluidRow(
          graphique("nuage", "Richesse et consommation par habitant"),
          graphique("histogramme", "Répartition des pays")
        )
      ),
      tabItem("renouvelables",
        fluidRow(graphique("carte", "Part des renouvelables par pays", 12, 460)),
        fluidRow(
          graphique("part_renouvelables", "Part des renouvelables dans le monde"),
          graphique("chaleur", "Part des renouvelables par région")
        )
      ),
      tabItem("donnees", fluidRow(box(width = 12, DTOutput("tableau"))))
    )
  )
)
