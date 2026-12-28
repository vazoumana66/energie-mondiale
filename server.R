function(input, output, session) {

  pays_choisis <- reactive(filter(pays, region %in% input$regions))
  regions_choisies <- reactive({
    req(input$regions)
    filter(regions, region %in% input$regions)
  })

  interactif <- function(graphe, ...) {
    renderPlotly(ggplotly(graphe() + theme_energie(), ...) %>%
                   layout(legend = list(orientation = "h", y = -.2, title = list(text = ""))))
  }
  fr <- function(x, decimales = 1) format(round(x, decimales), decimal.mark = ",", nsmall = decimales)

  output$carte_conso <- renderValueBox(valueBox(
    paste(fr(conso_mondiale / 1000), "PWh"),
    paste0("consommés en ", derniere_annee, ", +", fr(croissance_annuelle), " % par an depuis ", premiere_annee),
    icon = icon("bolt"), color = "black"))
  output$carte_fossiles <- renderValueBox(valueBox(
    paste(fr(part_fossiles), "%"), "d'énergies fossiles", icon = icon("industry"), color = "red"))
  output$carte_renouvelables <- renderValueBox(valueBox(
    paste(fr(part_renouvelables), "%"),
    paste0("de renouvelables, +", fr(evolution_renouvelables), " points en dix ans"),
    icon = icon("leaf"), color = "green"))
  output$carte_region <- renderValueBox(valueBox(
    croissance_regions$region[1],
    paste0("croissance la plus forte, +", fr(croissance_regions$croissance[1], 0), " % depuis ", premiere_annee),
    icon = icon("chart-line"), color = "orange"))

  output$mix_circulaire <- renderPlotly(circulaire_mix(input$annee))
  output$mix_barres <- interactif(reactive(barres_mix(input$annee)))

  output$evolution_sources <- interactif(reactive(courbe_sources()))
  output$top_pays <- interactif(reactive(barres_pays(pays_choisis(), input$annee)))
  output$mix_regions <- interactif(reactive(barres_mix_regions(regions_choisies(), input$annee)))

  output$croissance <- interactif(reactive(courbe_croissance(regions_choisies())))
  output$boites <- interactif(reactive(boites_par_habitant(pays_choisis(), input$annee)))
  output$nuage <- interactif(reactive(nuage_pib(pays_choisis(), input$annee)))
  output$histogramme <- interactif(reactive(histogramme_par_habitant(pays_choisis(), input$annee)))

  output$carte <- renderPlotly(carte_renouvelables(pays_choisis(), input$annee))
  output$part_renouvelables <- interactif(reactive(courbe_renouvelables()))
  output$chaleur <- interactif(reactive(chaleur_renouvelables(regions_choisies())))

  output$tableau <- renderDT({
    pays_choisis() %>%
      filter(year == input$annee) %>%
      transmute(Pays = pays, Région = region,
                `Consommation (TWh)` = round(primary_energy_consumption),
                `Énergie par habitant (kWh)` = round(energy_per_capita),
                `Renouvelables (%)` = round(renewables_share_energy, 1),
                `Fossiles (%)` = round(fossil_share_energy, 1))
  }, rownames = FALSE)
}
