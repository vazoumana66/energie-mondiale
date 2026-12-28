# Charge les données nettoyées et calcule les indicateurs partagés
# par le tableau de bord et le rapport.

library(tidyverse)

pays <- read_csv("data/pays.csv", show_col_types = FALSE)

toutes_regions <- read_csv("data/regions.csv", show_col_types = FALSE) %>%
  mutate(
    fossiles = coal_consumption + oil_consumption + gas_consumption,
    renouvelables = hydro_consumption + solar_consumption + wind_consumption +
      biofuel_consumption + other_renewable_consumption
  )

monde <- filter(toutes_regions, region == "Monde")
regions <- filter(toutes_regions, region != "Monde")

premiere_annee <- min(monde$year)
derniere_annee <- max(monde$year)
liste_regions <- sort(unique(regions$region))

noms_sources <- c(
  oil_consumption = "Pétrole", coal_consumption = "Charbon", gas_consumption = "Gaz",
  nuclear_consumption = "Nucléaire", hydro_consumption = "Hydraulique",
  wind_consumption = "Éolien", solar_consumption = "Solaire",
  biofuel_consumption = "Biocarburants", other_renewable_consumption = "Autres renouvelables"
)

mix_mondial <- function(annee) {
  monde %>%
    filter(year == annee) %>%
    select(all_of(names(noms_sources))) %>%
    pivot_longer(everything(), names_to = "source", values_to = "consommation") %>%
    mutate(source = noms_sources[source],
           part = 100 * consommation / sum(consommation)) %>%
    arrange(desc(consommation))
}

valeur <- function(donnees, colonne, annee) donnees[[colonne]][donnees$year == annee]

conso_mondiale <- valeur(monde, "primary_energy_consumption", derniere_annee)
croissance_annuelle <- 100 * ((conso_mondiale /
  valeur(monde, "primary_energy_consumption", premiere_annee))^
  (1 / (derniere_annee - premiere_annee)) - 1)

part_renouvelables <- valeur(monde, "renewables_share_energy", derniere_annee)
evolution_renouvelables <- part_renouvelables -
  valeur(monde, "renewables_share_energy", derniere_annee - 10)
part_fossiles <- valeur(monde, "fossil_share_energy", derniere_annee)

croissance_regions <- regions %>%
  group_by(region) %>%
  summarise(croissance = 100 * (primary_energy_consumption[year == derniere_annee] /
                                  primary_energy_consumption[year == premiere_annee] - 1)) %>%
  arrange(desc(croissance))
