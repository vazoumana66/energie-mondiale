# Prépare data/pays.csv et data/regions.csv à partir du fichier brut d'Our World in Data.
# À exécuter depuis la racine du projet.

library(tidyverse)

brut <- read_csv("data/owid-energy-data.csv", show_col_types = FALSE)

sources <- paste0(c("coal", "oil", "gas", "nuclear", "hydro", "solar", "wind",
                    "biofuel", "other_renewable"), "_consumption")

colonnes <- c("country", "year", "iso_code", "population", "gdp", sources,
              "primary_energy_consumption", "energy_per_capita",
              "renewables_share_energy", "fossil_share_energy")

donnees <- brut %>%
  select(all_of(colonnes)) %>%
  filter(between(year, 1990, 2022))

# Régions et monde : agrégats publiés par OWID, qui couvrent tous les pays.
noms_regions <- c("Africa" = "Afrique", "Asia" = "Asie", "Europe" = "Europe",
                  "North America" = "Amérique du Nord",
                  "South America" = "Amérique du Sud",
                  "Oceania" = "Océanie", "World" = "Monde")

regions <- donnees %>%
  filter(country %in% names(noms_regions)) %>%
  mutate(region = noms_regions[country], .before = 1) %>%
  select(-country, -iso_code, -gdp)

# Pays : lignes avec au moins une source renseignée. noms_pays.csv donne le nom
# français et la région de chaque code ISO, et écarte les zones agrégées.
noms_pays <- read_csv("data/noms_pays.csv", show_col_types = FALSE)

pays <- donnees %>%
  inner_join(noms_pays, by = "iso_code") %>%
  filter(if_any(all_of(setdiff(sources, "other_renewable_consumption")), ~ !is.na(.x))) %>%
  distinct(iso_code, year, .keep_all = TRUE) %>%
  select(pays, iso_code, region, year, population, gdp,
         primary_energy_consumption, energy_per_capita,
         renewables_share_energy, fossil_share_energy)

stopifnot(n_distinct(regions$region) == 7)

write_csv(pays, "data/pays.csv")
write_csv(regions, "data/regions.csv")
