# Énergie mondiale

Analyse de la consommation d'énergie de 1990 à 2022, par source, par région et par pays, avec une application R Shiny.

📄 [Rapport](rapport.pdf) · 💻 [Application](ui.R) · 🧹 [Nettoyage](scripts/nettoyage.R)

![Tableau de bord](images/tableau_de_bord.png)

## Résultats

**Les renouvelables ont doublé leur part en trente ans, mais les fossiles fournissent encore 83 % de l'énergie.**

<img src="images/part_renouvelables_regions.png" width="85%" alt="Répartition des sources d'énergie par région en 2022">

| Indicateur | 2022 |
| --- | --- |
| Consommation mondiale | 169 062 TWh |
| Énergies fossiles | 82,6 % |
| Renouvelables | 13,5 %, soit +4,5 points en dix ans |
| Croissance de l'Asie depuis 1990 | +254 % |

L'Asie explique 89 % de la hausse mondiale. L'Amérique du Sud est la région la plus renouvelable (36 %), l'Afrique la plus dépendante des fossiles (91 %).

## L'application

- **Vue d'ensemble** : consommation, part des fossiles et des renouvelables
- **Sources d'énergie** : évolution mondiale, principaux pays, mix par région
- **Régions du monde** : croissance, consommation par habitant et richesse
- **Renouvelables** : carte mondiale et progression par région
- **Données** : tableau filtrable de 108 pays

![Carte des renouvelables](images/carte_renouvelables.png)

## Recommandations

- Agir d'abord en Asie, où le charbon fournit 40 % de l'énergie
- Accélérer le solaire et l'éolien au-delà de la hausse de la demande
- Développer l'accès à l'énergie en Afrique par les renouvelables
- Adapter les objectifs au niveau de vie des pays

## Lancer l'application

```r
install.packages(c("tidyverse", "shiny", "shinydashboard", "plotly", "DT"))
shiny::runApp()
```

## Outils

R · tidyverse · ggplot2 · Plotly · Shiny

## Auteurs

KANTE Vazoumana · OULOBO Elmas Trésor  
Master 1 Data Science & IA, Université Félix Houphouët-Boigny

Données : [Our World in Data](https://github.com/owid/energy-data)
