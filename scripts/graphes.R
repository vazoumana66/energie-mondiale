# Fonctions graphiques communes au tableau de bord et au rapport.

library(ggplot2)
library(plotly)
library(scales)

vert <- "#2F6B4F"
ocre <- "#B5652B"
gris <- "#9AA0A6"

couleurs_sources <- c(
  "Pétrole" = "#6B4A3A", "Charbon" = "#3F4448", "Gaz" = "#C79A5B",
  "Nucléaire" = "#7A7FA8", "Renouvelables" = vert
)

couleurs_regions <- c(
  "Asie" = ocre, "Afrique" = "#C9A227", "Amérique du Sud" = vert,
  "Océanie" = "#7A7FA8", "Amérique du Nord" = "#4F7CAC", "Europe" = "#3F4448"
)

nombre <- label_number(big.mark = "\u202f", decimal.mark = ",")

theme_energie <- function(taille = 11, police = "") {
  theme_minimal(base_size = taille, base_family = police) +
    theme(
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(colour = "grey92", linewidth = .3),
      axis.title = element_text(colour = "grey35", size = rel(.9)),
      axis.text = element_text(colour = "grey25"),
      legend.position = "bottom", legend.title = element_blank(),
      plot.title = element_blank()
    )
}

par_groupe_de_sources <- function(donnees) {
  donnees %>%
    select(region, year, Charbon = coal_consumption, Pétrole = oil_consumption,
           Gaz = gas_consumption, Nucléaire = nuclear_consumption,
           Renouvelables = renouvelables) %>%
    pivot_longer(-c(region, year), names_to = "source", values_to = "consommation") %>%
    mutate(source = factor(source, levels = names(couleurs_sources)))
}

# Sources d'énergie ---------------------------------------------------------

barres_mix <- function(annee) {
  mix_mondial(annee) %>%
    mutate(type = case_when(source %in% c("Pétrole", "Charbon", "Gaz") ~ "Fossiles",
                            source == "Nucléaire" ~ "Nucléaire",
                            TRUE ~ "Renouvelables")) %>%
    ggplot(aes(consommation / 1000, reorder(source, consommation), fill = type)) +
    geom_col(width = .68) +
    scale_fill_manual(values = c("Fossiles" = "#6B4A3A", "Nucléaire" = "#7A7FA8",
                                 "Renouvelables" = vert)) +
    scale_x_continuous(labels = nombre) +
    labs(x = "Consommation (milliers de TWh)", y = NULL)
}

circulaire_mix <- function(annee) {
  parts <- mix_mondial(annee) %>%
    mutate(groupe = if_else(source %in% names(couleurs_sources), source, "Renouvelables")) %>%
    group_by(groupe) %>%
    summarise(part = sum(part))
  plot_ly(parts, labels = ~groupe, values = ~part, type = "pie", sort = FALSE,
          textinfo = "label+percent",
          marker = list(colors = unname(couleurs_sources[parts$groupe]),
                        line = list(color = "white", width = 1))) %>%
    layout(showlegend = FALSE)
}

courbe_sources <- function() {
  par_groupe_de_sources(monde) %>%
    ggplot(aes(year, consommation / 1000, colour = source)) +
    geom_line(linewidth = .8) +
    scale_colour_manual(values = couleurs_sources) +
    scale_y_continuous(labels = nombre, limits = c(0, NA)) +
    labs(x = NULL, y = "Consommation (milliers de TWh)")
}

barres_pays <- function(donnees, annee, n = 10) {
  donnees %>%
    filter(year == annee) %>%
    slice_max(primary_energy_consumption, n = n) %>%
    ggplot(aes(primary_energy_consumption / 1000,
               reorder(pays, primary_energy_consumption))) +
    geom_col(fill = vert, width = .68) +
    scale_x_continuous(labels = nombre) +
    labs(x = "Consommation (milliers de TWh)", y = NULL)
}

# Régions du monde ----------------------------------------------------------

courbe_croissance <- function(donnees) {
  donnees %>%
    group_by(region) %>%
    mutate(indice = 100 * primary_energy_consumption /
             primary_energy_consumption[year == premiere_annee]) %>%
    ungroup() %>%
    ggplot(aes(year, indice, colour = region)) +
    geom_hline(yintercept = 100, linetype = "dashed", colour = "grey60", linewidth = .3) +
    geom_line(linewidth = .8) +
    scale_colour_manual(values = couleurs_regions) +
    labs(x = NULL, y = paste0("Indice (", premiere_annee, " = 100)"))
}

barres_mix_regions <- function(donnees, annee) {
  par_groupe_de_sources(filter(donnees, year == annee)) %>%
    group_by(region) %>%
    mutate(part = consommation / sum(consommation),
           fossile = sum(part[source %in% c("Charbon", "Pétrole", "Gaz")])) %>%
    ungroup() %>%
    ggplot(aes(part, reorder(region, fossile), fill = source)) +
    geom_col(width = .68, colour = "white", linewidth = .3,
             position = position_stack(reverse = TRUE)) +
    scale_fill_manual(values = couleurs_sources) +
    scale_x_continuous(labels = label_percent(suffix = " %"), expand = expansion(c(0, .02))) +
    labs(x = "Part de la consommation", y = NULL)
}

boites_par_habitant <- function(donnees, annee) {
  donnees %>%
    filter(year == annee, energy_per_capita > 0) %>%
    ggplot(aes(reorder(region, energy_per_capita, median), energy_per_capita / 1000)) +
    geom_boxplot(fill = "#E6EEE9", colour = vert, linewidth = .4, width = .6,
                 outlier.size = 1) +
    scale_y_continuous(labels = nombre) +
    labs(x = NULL, y = "Énergie par habitant (MWh)")
}

# Énergies renouvelables ----------------------------------------------------

courbe_renouvelables <- function() {
  ggplot(monde, aes(year, renewables_share_energy)) +
    geom_area(fill = vert, alpha = .12) +
    geom_line(colour = vert, linewidth = .9) +
    scale_y_continuous(labels = label_number(suffix = " %"), limits = c(0, NA)) +
    labs(x = NULL, y = "Part des renouvelables")
}

chaleur_renouvelables <- function(donnees) {
  donnees %>%
    ggplot(aes(year, reorder(region, renewables_share_energy), fill = renewables_share_energy)) +
    geom_tile() +
    scale_fill_gradient(low = "#EEF3F0", high = "#1F4D38",
                        labels = label_number(suffix = " %")) +
    scale_x_continuous(expand = c(0, 0)) +
    labs(x = NULL, y = NULL, fill = "%")
}

carte_renouvelables <- function(donnees, annee) {
  donnees %>%
    filter(year == annee, !is.na(renewables_share_energy)) %>%
    plot_geo() %>%
    add_trace(z = ~renewables_share_energy, locations = ~iso_code, text = ~pays,
              color = ~renewables_share_energy, colors = c("#EEF3F0", "#1F4D38"),
              marker = list(line = list(color = "white", width = .5))) %>%
    colorbar(title = "%") %>%
    layout(geo = list(showframe = FALSE, showcoastlines = FALSE, showland = TRUE,
                      landcolor = "#E9E9E9", projection = list(type = "natural earth")))
}

# Énergie et richesse -------------------------------------------------------

nuage_pib <- function(donnees, annee) {
  donnees %>%
    filter(year == annee, gdp > 0, energy_per_capita > 0) %>%
    ggplot(aes(gdp / population, energy_per_capita / 1000, colour = region, text = pays)) +
    geom_point(size = 1.8, alpha = .85) +
    scale_x_log10(labels = nombre) +
    scale_y_log10(labels = nombre) +
    scale_colour_manual(values = couleurs_regions) +
    labs(x = "PIB par habitant (dollars, échelle log)",
         y = "Énergie par habitant (MWh, échelle log)")
}

histogramme_par_habitant <- function(donnees, annee) {
  donnees %>%
    filter(year == annee, energy_per_capita > 0) %>%
    ggplot(aes(energy_per_capita / 1000)) +
    geom_histogram(binwidth = 10, boundary = 0, fill = vert, colour = "white") +
    labs(x = "Énergie par habitant (MWh)", y = "Nombre de pays")
}
